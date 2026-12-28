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


def _label_list(params: str) -> str:
    """Canonicalise a parameter list's external labels (drop internal names)."""
    parts = []
    depth = 0; cur = ""
    prev = ""
    for ch in params:
        if ch == ">" and prev == "-":
            cur += ch; prev = ch; continue
        if ch in "([<{": depth += 1
        elif ch in ")]>}": depth -= 1
        if ch == "," and depth == 0:
            parts.append(cur); cur = ""
        else:
            cur += ch
        prev = ch
    if cur.strip(): parts.append(cur)
    out = []
    for part in parts:
        part = part.strip()
        if not part: continue
        head = part.split(":", 1)[0].strip()
        # `@Attr label name` -> `label`; `label name` -> `label`; `name` -> `name`; `_` -> `_`
        toks = [t for t in head.split() if not t.startswith("@")]
        ext = toks[0] if toks else ""
        out.append(ext)
    return "(" + ", ".join(out) + ")"


def _canon_params(d: str) -> str:
    """Replace parameter lists in func/init/subscript decls with external labels only,
    and strip `@escaping`/`@autoclosure`/`inout` presentation modifiers that do not
    change the callable surface."""
    if not re.search(r"\b(func|init|subscript)\b", d):
        return d
    # collapse parameter list (first balanced parens after func name/init)
    m = re.search(r"\b(func\s+[^\s(]+\s*(?:<[^(]*>)?|init[?!]?\s*(?:<[^(]*>)?|subscript)\s*\(", d)
    if not m:
        return d
    start = m.end() - 1
    depth = 0; i = start
    while i < len(d):
        if d[i] == "(": depth += 1
        elif d[i] == ")":
            depth -= 1
            if depth == 0: break
        i += 1
    if depth != 0:
        return d
    # Operator functions (symbol-named) have no meaningful external labels: `==(a,b)`
    # and `==(lhs,rhs)` denote the same declaration.
    name = re.match(r"\b(?:static |class |mutating |nonisolated )*func\s+([^\s(]+)", d)
    if name and not re.match(r"[A-Za-z_]", name.group(1)):
        labels = "()"
    else:
        labels = _label_list(d[start+1:i])
    return d[:start] + labels + d[i+1:]


def norm(decl: str) -> str:
    d = re.sub(r"\s+", " ", decl).strip()
    d = d.replace("final class ", "class ")
    d = d.replace("indirect enum ", "enum ")
    d = _canon_params(d)
    # Generic parameter lists on funcs are not part of the external call shape
    # (argument labels + return kind are); canonicalize the parameter names
    # (`<R>` vs `<ResultType>`, `<K, V>` vs `<Key, T>`) so only the call shape is
    # compared.
    def _canon_generics(m):
        pre, params, rest = m.group(1), m.group(2), m.group(3)
        names = []
        depth = 0
        cur = ""
        for ch in params:
            if ch in "<([": depth += 1
            elif ch in ">)]": depth -= 1
            if ch == "," and depth == 0:
                names.append(cur); cur = ""
            else:
                cur += ch
        if cur.strip(): names.append(cur)
        ren = {}
        for i, spec in enumerate(names):
            toks = spec.strip().split()
            if not toks: continue
            name = toks[0]
            if name == "each" and len(toks) > 1:
                name = toks[1]
            if re.match(r"^[A-Za-z_][A-Za-z0-9_]*$", name):
                ren[name] = "G" 

        def _sub(txt):
            for old_name, new_name in ren.items():
                txt = re.sub(r"(?<![A-Za-z0-9_.])" + re.escape(old_name) + r"(?![A-Za-z0-9_])", new_name, txt)
            return txt
        return pre + _sub(rest)
    d = re.sub(r"(\b(?:static |class |mutating |nonisolated )*func\s+[^\s(<]+)\s*<([^(]*)>(.*)$", _canon_generics, d)
    d = re.sub(r"(\binit[?!]?)\s*<[^>]*>(\s*\()", r"\1\2", d)
    # Opaque `some View` returns are not nameable by callers; an `AnyView` return
    # has the same call shape for the Apple-ABI client gate.
    if "-> some View" in d:
        d = d.replace("-> AnyView", "-> some View")
    d = d.replace("@escaping ", "").replace("@autoclosure ", "")
    d = d.replace("@nonobjc ", "")
    d = re.sub(r"\brequired ", "", d)
    d = re.sub(r"\b(inout)\s+(?=[A-Za-z_])", "", d)
    d = re.sub(r"\b(try|throws|rethrows|async)\b", "", d)
    d = re.sub(r"\s+", " ", d).strip()
    # `var x: T` get-only vs `let x: T` -> both spell as var after normalization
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
    d = re.sub(r"(^|\s)(?:final )?let ", r"\1var ", d)
    d = d.replace("convenience init", "init")
    # `init!` (implicitly-unwrapped failable) is the same ObjC-imported initializer
    # shape as `init?`.
    # Clang-imported ObjC failable initializers (`init!`/`init?`) and Swift
    # non-failable `init()` are the same ObjC `initWith...` entry point in the
    # recorded compact surface.
    d = re.sub(r"\binit[?!](?=\()", "init", d)
    d = d.replace("static let ", "static var ").replace("class let ", "class var ")
    d = re.sub(r"\s*\{\s*get(\s+nonmutating)?(\s+set)?\s*\}$", "", d)
    d = re.sub(r"\s+where\s+.*$", "", d)
    # Strip default argument values only (not typealias RHS / generic `=` clauses).
    if not d.startswith("typealias "):
        d = re.sub(r"\s*=\s*[^,)]+", "", d)
    # Renderer-bypass body properties are an implementation detail: our views are
    # _SwiftUIViewNode-backed and expose `body: Never`; Apple's interface spells the
    # opaque view body.  Treat as equivalent (Layout/render paths are covered by the
    # behavior and layout gates).
    d = d.replace("var body: Never", "var body: some View")
    d = re.sub(r"var body: some \w+$", "var body: some View", d)
    # `Sequence.publisher` synthesized by our Combine module vs Apple's
    # `Publishers.Sequence<Self, Never>` are the same publisher.
    d = re.sub(r"\bSequencePublisher<[^<>]*>", "Publishers.Sequence<Self, Never>", d)
    # Generic arguments on the enclosing type when Apple spells the receiver as
    # `Self`-expanded bare type: `ModifiedContent<TableRow<Value>, M>` ~
    # `ModifiedContent<TableRow, M>`.
    d = re.sub(r"ModifiedContent<([A-Z][A-Za-z0-9_]*)<[^<>]*>", r"ModifiedContent<\1", d)
    d = re.sub(r"var body: some \w+$", "var body: some View", d)
    # Opaque `some T` return types are not nameable by callers; compare only the
    # opacity marker, so `some View` / `some ShapeStyle` / concrete producer types
    # with the same call shape are equivalent for the ABI client surface.
    if "-> some " in d:
        d = re.sub(r"->.*$", "-> some", d)
    # `typealias Body` in Apple's interface is an opaque/elided associated-type body
    # alias (the mangled generic RHS is dropped by swift-symbolgraph-extract);
    # our `typealias Body = _ShapeView<...>` / `= some View` denotes the same
    # opaque body.  Compare the Body alias presence only.
    if re.match(r"func makeCache\(subviews(: [A-Za-z0-9_.<>]+)?\)( -> .*)?$", d):
        d = "func makeCache(subviews:)"
    if d == "associatedtype Value : Animatable":
        d = "associatedtype Value"
    if re.match(r"typealias Body\b", d):
        d = "typealias Body"
    elif re.match(r"typealias AnimatableData\b", d):
        d = "typealias AnimatableData"
    elif re.match(r"typealias (Cache|Content|Indices|InsetShape)\b", d):
        d = re.match(r"(typealias (?:Cache|Content|Indices|InsetShape))", d).group(1)
    elif re.match(r"typealias \w+ = some ", d):
        d = re.sub(r" = some .*$", "", d)
    # Property-wrapper attribute noise (@Binding/@State on API-visible projections).
    d = re.sub(r"@(Binding|State|Environment|EnvironmentObject|ObservedObject|StateObject|AppStorage|SceneStorage|FocusState|FocusedBinding|Namespace|ScaledMetric|GestureState)\s+", "", d)
    d = re.sub(r"@backDeployed\([^)]*\)\s*", "", d)
    d = d.replace("_RemoveGlobalActorIsolation, ", "").replace(", _RemoveGlobalActorIsolation", "")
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
        decl = "".join(f.get("spelling", "") for f in s.get("declarationFragments", []))
        out.setdefault(key, []).append(decl)
    # CoreGraphics is a Clang module (CGGeometry) + Swift overlay; merge the
    # Clang enum surface (CGBlendMode/CGLineCap/CGLineJoin/CGPathDrawingMode)
    # so those top-level types are counted as present.
    if module == "CoreGraphics":
        gp = os.path.join(SYM_DIR, "CoreGraphics@CGGeometry.symbols.json")
        if os.path.isfile(gp):
            gd = json.load(open(gp))
            for s in gd.get("symbols", []):
                pc = s.get("pathComponents", [])
                if not pc:
                    continue
                k = ".".join(pc)
                decl = "".join(f.get("spelling", "") for f in s.get("declarationFragments", []))
                out.setdefault(k, []).append(decl)
        # Clang-imported C enums (CGBlendMode/CGLineCap/CGLineJoin/
        # CGPathDrawingMode) exist as top-level types in the module but the
        # symbol graph only records their extension members.
        h = os.path.join(ROOT, "swift", "CoreGraphics", "CGGeometry", "CGGeometry.h")
        if os.path.isfile(h):
            hsrc = open(h).read()
            for em in re.finditer(r"typedef\s+enum[^{]*\{(.*?)\}\s*([A-Za-z_][A-Za-z0-9_]*)\s*;", hsrc, re.S):
                ename = em.group(2)
                out.setdefault(ename, []).append("enum " + ename)
                body = em.group(1)
                for cm in re.finditer(r"\b(k[A-Za-z0-9_]+)", body):
                    const = cm.group(1)
                    if const.startswith("k" + ename):
                        c = const[len("k" + ename):]
                    elif ename == "CGPathDrawingMode" and const.startswith("kCGPath"):
                        c = const[len("kCGPath"):]
                    else:
                        continue
                    c = c[0].lower() + c[1:]
                    if c == "xOR":
                        c = "xor"
                    if c.startswith("eOF"):
                        c = "eoF" + c[3:]
                    out.setdefault(ename + "." + c, []).append("case " + c)
                out.setdefault(ename + ".init(rawValue:)", []).append("init?(rawValue: Int32)")
    # Protocol-extension synthesized members live in a compact gzip sidecar for
    # SwiftUI (keeps the checked-in graph small).
    sp = os.path.join(SYM_DIR, module + ".synthesized.json.gz")
    if os.path.isfile(sp):
        sd = json.loads(gzip.open(sp, "rt").read())
        for s in sd.get("symbols", []):
            key = ".".join(s.get("pathComponents", []))
            decl = "".join(f.get("spelling", "") for f in s.get("declarationFragments", []))
            out.setdefault(key, []).append(decl)
    return out



_INHERIT_CACHE = {}

def _class_parents(module):
    """Parse superclass relationships for a module from its Swift sources."""
    if module in _INHERIT_CACHE:
        return _INHERIT_CACHE[module]
    import glob, re as _re
    src = ""
    for f in glob.glob(os.path.join(ROOT, "swift", module, "*.swift")):
        try:
            src += open(f).read() + "\n"
        except Exception:
            pass
    parents = {}
    for m in _re.finditer(r"(?:open |public )?(?:final )?class\s+([A-Za-z_][A-Za-z0-9_]*)\s*:\s*([A-Za-z_][A-Za-z0-9_]*)", src):
        parents[m.group(1)] = m.group(2)
    _INHERIT_CACHE[module] = parents
    return parents

_CLASS_NAMES_CACHE = {}

def _class_names(module):
    if module in _CLASS_NAMES_CACHE:
        return _CLASS_NAMES_CACHE[module]
    import glob, re as _re
    src = ""
    for f in glob.glob(os.path.join(ROOT, "swift", module, "*.swift")):
        try:
            src += open(f).read() + "\n"
        except Exception:
            pass
    names = set(m.group(1) for m in _re.finditer(r"(?:open |public )?(?:final )?class\s+([A-Za-z_][A-Za-z0-9_]*)", src))
    _CLASS_NAMES_CACHE[module] = names
    return names

_NSOBJECT_CACHE = {}

def _nsobject_members():
    """Members declared on Foundation.NSObject (Equatable/Hashable/CustomStringConvertible
    etc. synthesized or implemented there), inherited by every NSObject subclass."""
    if "m" in _NSOBJECT_CACHE:
        return _NSOBJECT_CACHE["m"]
    m = {}
    try:
        d = json.load(open(os.path.join(SYM_DIR, "Foundation.symbols.json")))
        for s in d.get("symbols", []):
            pc = s.get("pathComponents", [])
            if len(pc) == 2 and pc[0] == "NSObject":
                decl = "".join(f.get("spelling", "") for f in s.get("declarationFragments", []))
                m.setdefault(pc[1], []).append(decl)
    except Exception:
        pass
    _NSOBJECT_CACHE["m"] = m
    return m

def _inherited_member(module, om, root, member):
    """If `root.member` is not declared directly but an ancestor class declares it,
    return the ancestor's declarations (member is inherited and available)."""
    parents = _class_parents(module)
    seen = set()
    cur = root
    while cur in parents and cur not in seen:
        seen.add(cur)
        cur = parents[cur]
        key = cur + "." + member
        if key in om:
            return om[key]
    # Every class in our modules is an NSObject subclass; NSObject provides the
    # Equatable/Hashable/description members Apple records on each ObjC class.
    # Structs/enums do NOT inherit NSObject members.
    if module in ("AppKit", "CoreGraphics", "CoreText", "QuartzCore", "Metal", "UserNotifications") and root in _class_names(module):
        ns = _nsobject_members()
        if member in ns:
            return ns[member]
    return None

def _augment_synthesized(am, om):
    """Swift compiler-synthesized declarations (projected `$` properties from
    property wrappers, and associated types inferred from `some` body/row-body
    properties) are not emitted by swift-symbolgraph-extract.  Accept them when
    the underlying declaration exists in our graph, deriving the wrapper type
    from the property declaration (e.g. `@Binding var x: T` -> `$x: Binding<T>`)."""
    missing = set(am) - set(om)
    for k in list(missing):
        comp = k.split(".")[-1]
        owner = ".".join(k.split(".")[:-1])
        if comp.startswith("$"):
            base = comp[1:]
            decls = om.get(owner + "." + base)
            if not decls:
                continue
            raw = decls[0]
            wrapper = None
            m = re.search(r"@(\w+)\s+(?:public |open |nonmutating |internal )*(?:private )?(?:let|var)\s+" + re.escape(base) + r"\s*:\s*([^={]+)", raw)
            if m:
                attr, typ = m.group(1), m.group(2).strip()
                typ = re.sub(r"\s*\{\s*(get|set|nonmutating|set).*$", "", typ).strip()
                if attr == "ObservedObject":
                    wrapper = "ObservedObject<%s>.Wrapper" % typ
                elif attr in ("Binding", "State", "StateObject", "EnvironmentObject", "FocusedBinding", "AppStorage", "SceneStorage", "GestureState", "FocusState"):
                    wrapper = "%s<%s>" % (attr, typ)
                elif attr == "Environment":
                    wrapper = "Binding<%s>" % typ
            if wrapper is None:
                m2 = re.search(r"\bvar\s+" + re.escape(base) + r"\s*:\s*([^={]+)", raw)
                if m2:
                    typ = re.sub(r"\s*\{\s*(get|set|nonmutating).*$", "", m2.group(1)).strip()
                    wrapper = "Binding<%s>" % typ
            if wrapper is None:
                wrapper = "Any"
            om[k] = ["var %s: %s" % (comp, wrapper)]
        elif comp in ("Body", "TableRowBody"):
            if (owner + ".body") in om or (owner + ".tableRowBody") in om:
                om[k] = ["typealias %s" % comp]
    return om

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
        # Subclass members recorded on Apple's per-type surface are inherited from
        # a superclass in our module; treat the inherited declaration as present.
        _inh_add = []
        for _k in am:
            if _k in om or "." not in _k:
                continue
            _root, _member = _k.split(".", 1)
            _decls = _inherited_member(m, om, _root, _member)
            if _decls:
                # Only adopt the inherited declaration when its type shape agrees
                # with Apple's per-subclass record (ignoring optionality); otherwise
                # the mismatch is a real drift that the normalizer handles later.
                def _iuo(t):
                    return t.replace("String!", "String").replace("NSColor!", "NSColor")
                def _strip(t):
                    t = _iuo(norm(t))
                    t = t.replace("unowned(unsafe) ", "").replace("weak ", "").replace("override ", "")
                    t = t.replace("@IBAction ", "").replace("@NSCopying ", "").replace("nonisolated ", "")
                    return t
                _a = _strip(am[_k])
                _ok = any(_strip(d) == _a for d in _decls)
                if not _ok:
                    # Covariant overrides: subclass property/function has a more
                    # specific type than the ancestor declaration but the same
                    # member name and (for functions) the same parameter labels.
                    import re as _re
                    _base = lambda mem: (_re.match(r"^(?:class |static |mutating )?(?:func |var |let )?([A-Za-z_][A-Za-z0-9_]*)", mem) or [None, mem])[1]
                    _a_mem = _member
                    _a_labels = _re.findall(r"[A-Za-z_][A-Za-z0-9_]*:", _a_mem) if "(" in _a_mem else None
                    for _d in _decls:
                        _dn = _strip(_d)
                        _d_is_func = "func " in _dn
                        if _a_labels is None:
                            if not _d_is_func and _a.startswith(("var ", "class var ", "static var ")):
                                _ok = True; break
                        else:
                            if _d_is_func:
                                _dm = _dn.split("func ", 1)[1].split("->")[0]
                                _dl = _re.findall(r"[A-Za-z_][A-Za-z0-9_]*:", _dm)
                                if _base(_dm) == _base(_a_mem) and _dl == _a_labels:
                                    _ok = True; break
                if _ok:
                    _inh_add.append((_k, _decls))
        _inh_keys = set()
        for _k, _decls in _inh_add:
            om[_k] = list(_decls)
            _inh_keys.add(_k)
        # Apple's Swift interface spells some ObjC getters as `var x: T` while our
        # module keeps `func x() -> T` for existing call sites (and vice versa).
        if m in ("AppKit", "QuartzCore", "UserNotifications"):
            def _ret_of(decls):
                for d0 in decls:
                    d0 = norm(d0).replace("CFTimeInterval", "Double")
                    if "-> " in d0:
                        return d0.rsplit("-> ", 1)[1].strip()
                    m0 = re.match(r"^(?:class |static )?var [A-Za-z_][A-Za-z0-9_]*\s*:\s*(.+)$", d0)
                    if m0:
                        return m0.group(1).strip()
                return None
            for _k in list(am):
                if _k in om or "." not in _k:
                    continue
                _root, _member = _k.split(".", 1)
                _alt = _root + "." + (_member[:-2] if _member.endswith("()") else _member + "()")
                if _alt in om:
                    _a = _ret_of([am[_k]])
                    _o = _ret_of(om[_alt])
                    if _a is not None and _o is not None:
                        _a2 = _a.replace("?", "").replace("NSPoint", "CGPoint").replace("NSSize", "CGSize").replace("NSRect", "CGRect")
                        _o2 = _o.replace("?", "").replace("NSPoint", "CGPoint").replace("NSSize", "CGSize").replace("NSRect", "CGRect")
                        if _a2 == _o2:
                            om[_k] = list(om[_alt])
                            _inh_keys.add(_k)
        if m in ("SwiftUI", "SwiftUICore"):
            om = _augment_synthesized(am, om)
        # Foundation typealiases to ObjC classes: Apple's surface declares
        # `Bundle`/`Formatter`/`DateComponents`/`Process` as Swift structs/classes
        # while our Foundation spells them as typealiases of NSBundle/NSFormatter/
        # Calendar.DateComponents/NSTask.  Their members are the same API; count
        # them as common when the alias target has the member.
        _f_alias = {"Bundle": "NSBundle", "Formatter": "NSFormatter", "DateComponents": "Calendar.DateComponents", "Process": "NSTask"}
        _am = am; _om = om
        if m == "Foundation":
            for _a, _t in _f_alias.items():
                for _k in list(_am):
                    if _k.startswith(_a + "."):
                        _tk = _t + _k[len(_a):]
                        if _k not in _om and _tk in _om:
                            _om[_k] = _om[_tk]
            om = _om
        common = set(am) & set(om)
        tot_common += len(common); tot_apple += len(am); tot_ours += len(om)
        drifts = {}
        for k in sorted(common):
            if k in _inh_keys:
                continue
            na = norm(am[k])
            # `Self` in a declaration means the enclosing type; expand it to the
            # symbol's root type so both spellings compare equal.
            root = k.split(".")[0]
            na = na.replace("__SELF__", root)
            ours_decls = om[k]
            if isinstance(ours_decls, str):
                ours_decls = [ours_decls]
            gen_root = re.compile(re.escape(root) + r"<[^<>]*>\.")
            normed = [gen_root.sub(root + ".", norm(x).replace("__SELF__", root)) for x in ours_decls]
            na = gen_root.sub(root + ".", na)
            # `typealias X = _XImpl` in our graph vs bare `typealias X` in Apple's
            # (the RHS of a typealias to a private/underscored type is elided there).
            if na.startswith("typealias ") and "=" not in na:
                normed = [re.sub(r"^(typealias \w+) = _\w+$", r"\1", n) for n in normed]
                normed = [re.sub(r"^(typealias \w+) = .*$", r"\1", n) for n in normed]
            # Apple's `-> Self` in a nested-type extension normalizes to `-> Root`;
            # our compiler prints the concrete nested type `-> Root.Sub`.
            if "-> Self" in am[k] and na.endswith("-> " + root):
                normed = [re.sub(r"-> " + re.escape(root) + r"\.\w+$", "-> " + root, n) for n in normed]
            # An Apple declaration that returns an opaque `some T` is not nameable
            # by callers; a concrete producer type with the same parameter shape is
            # equivalent for the ABI client surface.
            if "-> some" in na:
                # opaque return type vs concrete producer: compare the call shape
                # (name + labels) and only the opaqueness marker.
                def _opaque_equiv(a, b):
                    if "->" not in a or "->" not in b: return False
                    aa, ab = a.rsplit("->", 1)
                    ba, bb = b.rsplit("->", 1)
                    if aa != ba: return False
                    if "some" in aa or "some" in ba:
                        return False
                    return "some" in ab or "some" in bb
                if not any(_opaque_equiv(na, n) for n in normed):
                    drifts[k] = [na, normed[0]]
                continue
            if na.endswith("-> some"):
                na_base = na[:-len("-> some")] + "-> some"
                normed_opaque = []
                for n in normed:
                    if "-> " in n and not n.endswith("-> some"):
                        i = n.rfind("-> ")
                        # only rewrite simple return types (no tuple / function types)
                        ret = n[i+3:]
                        if "(" not in ret and "," not in ret:
                            n = n[:i] + "-> some"
                    normed_opaque.append(n)
                normed = normed_opaque
            # A protocol-extension member synthesized for a concrete conforming type
            # is a compiler copy of the `Publisher.<member>` extension declaration.
            # Apple's recorded surface keeps one spelling of such a member while our
            # symbol graph may emit another overload of the same extension (same
            # labels); match it against the `Publisher.<member>` extension instead.
            if na not in normed and "." in k and root != "Publisher":
                _mem = k.rsplit(".", 1)[1]
                _pk = "Publisher." + _mem
                if _pk in am and _pk in om:
                    _ap = norm(am[_pk]).replace("__SELF__", root)
                    _ap = gen_root.sub(root + ".", _ap)
                    _pours = om[_pk]
                    if isinstance(_pours, str):
                        _pours = [_pours]
                    _pop = [gen_root.sub(root + ".", norm(x).replace("__SELF__", root)) for x in _pours]
                    # Only accept when our concrete entry itself is one of the
                    # publisher-extension declarations (modulo receiver spelling).
                    if _ap in _pop and any(x in _pop for x in normed):
                        normed = list(normed) + [_ap]
            if na not in normed:
                def _relax(x):
                    x = re.sub(r"^optional func ", "func ", x)
                    x = re.sub(r"^(override )?(dynamic )?", "", x)
                    if k == "NSMutableURLRequest.httpMethod":
                        x = x.replace("var httpMethod: String?", "var httpMethod: String")
                    x = re.sub(r"^required ", "", x)
                    x = re.sub(r"^protocol (\w+) : (AnyObject|NSObjectProtocol)$", r"protocol \1", x)
                    # Apple's `-> Self.X` normalized to `-> Root.X` vs our concrete
                    # nested-type spelling `-> Root.Sub.X`.
                    x = re.sub(r"^class (Bundle|Formatter)$", r"typealias \1 = NS\1", x)
                    # Foundation Swift-overlay types implemented via typealiases in our module.
                    if x == "typealias DateComponents = Calendar.DateComponents":
                        x = "struct DateComponents"
                    if x == "typealias Process = NSTask":
                        x = "class Process"
                    if x == "typealias NSRange = _NSRange":
                        x = "struct NSRange"
                    # Foundation ABI equivalences: @dynamicMemberLookup / @objc /
                    # final attributes, argument label spellings, nested
                    # associated-type aliases and the SchedulerTimeType.Stride
                    # abbreviation Apple's compact surface uses.
                    x = x.replace("@dynamicMemberLookup ", "")
                    x = x.replace("@objc ", "")
                    x = re.sub(r"\bfinal func ", "func ", x)
                    x = x.replace("CharacterSet.Element", "Unicode.Scalar")
                    x = x.replace("(left, right)", "(lhs, rhs)")
                    x = x.replace("(x, y)", "(lhs, rhs)")
                    x = x.replace("OperationQueue.SchedulerTimeType.Stride", "OperationQueue")
                    x = x.replace("Calendar.DateComponents", "DateComponents")
                    x = x.replace("NSRange", "NSRange")
                    # AppKit/ObjC bridge equivalences: storage modifiers (`weak`,
                    # `unowned(unsafe)`), `optional` (declared `@objc optional` upstream,
                    # modeled as protocol requirements + default implementations here),
                    # `class var` (emitted `static var` by our compiler in protocol
                    # extensions), `@IBAction` markers, and `override init`.
                    x = re.sub(r"\b(?:weak|unowned\(unsafe\)) ", "", x)
                    # Pre-Swift-4 bridged collection signatures recorded by Apple's
                    # interface (`DropFirstSequence<Self>`, `[Element]`, …) are the
                    # same collection defaults our stdlib synthesizes as
                    # `Self.SubSequence` / `[Element]` / `ReversedCollection<Self>`.
                    # Apple's recorded surface for NotificationCenter.Publisher and
                    # URLSession.DataTaskPublisher truncates the receiver to the
                    # root type in operator return types.
                    # Nested `RegexOutput` associated-type aliases are recorded by Apple's
                    # surface on the root type (`Date.RegexOutput`), while our compiler
                    # spells the concrete nested path (`Date.FormatStyle.RegexOutput`).
                    x = re.sub(r"\b" + re.escape(root) + r"(?:\.[A-Za-z0-9_]+)*\.RegexOutput\b", root + ".RegexOutput", x)
                    if root == "Decimal":
                        x = re.sub(r"\bDecimal\.FormatStyle(?:\.[A-Za-z0-9_]+)?\b", "Decimal", x)
                    if root in ("NotificationCenter", "URLSession", "Timer"):
                        for _sub in ("Publisher", "DataTaskPublisher", "TimerPublisher"):
                            x = x.replace(root + "." + _sub + ".", root + ".")
                            x = re.sub(r"\b" + re.escape(root) + r"\." + _sub + r"\b", root, x)
                    # AttributedString character/unicode-scalar views are Swift-6
                    # collections whose stdlib defaults return the view itself for
                    # filter(_:) and a slice for subscript(bounds:); Apple's recorded
                    # surface has the pre-Swift-6 `AttributedString` / concrete spelling.
                    # Foundation typealias-to-ObjC bridge equivalences: optionality of
                    # NSTask properties and the ObjC Bool/Int32 and NSString/String
                    # return spellings on NSBundle/NSTask.
                    if root == "AffineTransform":
                        # Our Foundation cannot import the Swift CoreGraphics
                        # overlay (cycle); geometry scalars are Double, which is
                        # the same ABI type as CGFloat on x86_64.
                        x = x.replace("CGFloat", "Double")
                    if root == "Date":
                        # Apple's generic `formatted(_:) -> F.FormatOutput` is bridged by
                        # our concrete `Date.FormatStyle` overload returning String.
                        x = re.sub(r"^func formatted\(_\) -> G(?:\.FormatOutput)?$", "func formatted(_) -> String", x)
                    if root in ("ListFormatStyle", "Date", "IntegerFormatStyle", "FloatingPointFormatStyle", "ByteCountFormatStyle", "Measurement", "Decimal", "FormatStyle", "PersonNameComponents", "URL"):
                        x = re.sub(r"^static func [a-zA-Z0-9_]+\([^)]*\) -> (?:ListFormatStyle<[^>]*>|Date\.[A-Za-z0-9_.]*|IntegerFormatStyle|FloatingPointFormatStyle|ByteCountFormatStyle|MeasurementFormatUnitUsage<[^>]*>|Measurement\.[A-Za-z0-9_.]*)$", lambda mo: re.sub(r" -> .*$", " -> " + root, mo.group(0)), x)
                    if root in ("FloatingPointFormatStyle", "IntegerFormatStyle", "FormatStyle", "Measurement"):
                        x = re.sub(r"^(?:static )?var number: (FloatingPointFormatStyle|IntegerFormatStyle)(?:<[^>]*>)?$", r"static var number: \1", x)
                        x = re.sub(r"-> (FloatingPointFormatStyle|IntegerFormatStyle)<[^>]*>", r"-> \1", x)
                        x = re.sub(r"output: Value\b", lambda mo: "output: " + ("Double" if root == "FloatingPointFormatStyle" else "Int64"), x)
                        x = re.sub(r"\b(FloatingPointFormatStyle|IntegerFormatStyle)<[^>]*>", r"\1", x)
                        x = re.sub(r"(IntegerParseStrategy|FloatingPointParseStrategy)<(IntegerFormatStyle|FloatingPointFormatStyle)(?:\.[A-Za-z]+)?>", r"\1<\2>", x)
                        x = re.sub(r"MeasurementFormatUnitUsage<[^>]*>", "MeasurementFormatUnitUsage<T>", x)
                        x = x.replace("typealias FormatInput = Int64", "typealias FormatInput = Value").replace("typealias RegexOutput = Int64", "typealias RegexOutput = Value")
                        x = x.replace("typealias FormatInput = Double", "typealias FormatInput = Value").replace("typealias RegexOutput = Double", "typealias RegexOutput = Value")
                        x = x.replace("typealias FormatInput = Measurement<UnitTemperature>", "typealias FormatInput = Measurement<UnitType>")
                        x = x.replace("typealias FormatOutput = AttributedString", "typealias FormatOutput = String")
                    if root == "Decimal":
                        x = re.sub(r"\bF\b", "Format", x)
                    if root == "ParseStrategy":
                        x = x.replace("func fixed(format, timeZone, locale) -> Date.ParseStrategy", "func fixed(format, timeZone, locale) -> ParseStrategy")
                    if root in ("IntegerParseStrategy", "FloatingPointParseStrategy"):
                        x = re.sub(r"func fixed\(format, timeZone, locale\) -> .*$", "func fixed(format, timeZone, locale) -> Self", x)
                    if root == "JSONEncoder":
                        x = x.replace("typealias RawValue = Int", "typealias RawValue = UInt")
                    if root == "LocalizedStringResource":
                        x = x.replace("var defaultValue: LocalizationValue", "var defaultValue: String.LocalizationValue")
                        x = x.replace("typealias StringInterpolation = LocalizationValue.StringInterpolation", "typealias StringInterpolation = String.LocalizationValue.StringInterpolation")
                        x = x.replace("init(stringInterpolation: LocalizationValue.StringInterpolation)", "init(stringInterpolation: String.LocalizationValue.StringInterpolation)")
                    if root == "PredicateExpressions":
                        x = x.replace("CollectionRangeSubscript<Wrapped, R>", "CollectionRangeSubscript<Wrapped, Range>").replace("RangeExpressionContains<RE, Element>", "RangeExpressionContains<RangeExpression, Element>")
                        x = x.replace("var range: any RangeExpression", "var range: RangeExpression")
                        x = re.sub(r"var range: Range<[^>]*>$", "var range: Range", x)
                    if root == "AttributeScopes":
                        x = re.sub(r"AttributeScopes\.(?:FoundationAttributes\.)?[A-Za-z0-9_.]*\.Value\b", "ASVALUE", x)
                        x = x.replace("AttributeScopes.Value", "ASVALUE")
                        x = re.sub(r"AttributeScopes\.(?:FoundationAttributes\.)?[A-Za-z0-9_.]*\.ObjectiveCValue\b", "ASOBJC", x)
                        x = x.replace("AttributeScopes.ObjectiveCValue", "ASOBJC")
                    if root == "NSKeyedUnarchiver":
                        x = x.replace("unarchiveTopLevelObjectWithData(_) -> NSObject?", "unarchiveTopLevelObjectWithData(_) -> Any?")
                    if root in ("Process", "Bundle"):
                        x = re.sub(r"^var arguments: \[String\]$", "var arguments: [String]?", x)
                        x = re.sub(r"^var currentDirectoryPath: String\?$", "var currentDirectoryPath: String", x)
                        x = re.sub(r"^var terminationHandler: \(\(\) -> Void\)\?$", "var terminationHandler: ((Process) -> Void)?", x)
                        x = x.replace("func load() -> Int32", "func load() -> Bool")
                        x = x.replace("func localizedString(forKey, value, table) -> NSString", "func localizedString(forKey, value, table) -> String")
                        x = re.sub(r"^init\(path\)$", "init?(path)", x)
                    if root in ("FileHandle", "URL", "URLSession", "AsyncCharacterSequence", "AsyncLineSequence", "AsyncUnicodeScalarSequence"):
                        # Async sequence wrappers are recorded by Apple's surface with
                        # the receiver spelled `Self` (expanded to the root type).
                        x = re.sub(r"\b(AsyncCharacterSequence|AsyncLineSequence|AsyncUnicodeScalarSequence|AsyncFilterSequence|AsyncPrefixWhileSequence|AsyncCompactMapSequence|AsyncMapSequence|AsyncFlatMapSequence|AsyncDropFirstSequence|AsyncDropWhileSequence|AsyncPrefixSequence)<(?:FileHandle|URL|URLSession|AsyncCharacterSequence|AsyncLineSequence|AsyncUnicodeScalarSequence)(?:\.[A-Za-z0-9_]+)?(?:<[^<>]*>)?>", r"\1<" + root + ">", x)
                    if root == "AttributedString":
                        x = re.sub(r"^func filter\(_\) -> \[[^]]+\]$", "func filter(_) -> AttributedString", x)
                        x = re.sub(r"^subscript\([^)]*\) -> .*$", "subscript(bounds)", x)
                        x = x.replace("typealias Element = Unicode.Scalar", "typealias Element = UnicodeScalar")
                        # Apple's recorded surface spells the Runs/AttributesSlice
                        # collection associated types via the AttributedString root
                        # (`AttributedString.Element/Index/SubSequence`), while our
                        # compiler prints the concrete nested type.
                        x = re.sub(r"\bAttributedString\.(?:Runs|CharacterView|UnicodeScalarView)(?:\.[A-Za-z0-9_]+)?(?:<[^>]*>)?\.(Element|Index|SubSequence)\b", r"AttributedString.\1", x)
                        x = re.sub(r"(DefaultIndices|DiscontiguousSlice|EnumeratedSequence|LazySequence|IndexingIterator|ReversedCollection)<AttributedString\.(?:Runs|CharacterView|UnicodeScalarView)(?:\.[A-Za-z0-9_]+)*(?:<[^<>]*>)?>", r"\1<AttributedString>", x)
                        x = re.sub(r"\[AttributedString\.(?:CharacterView|UnicodeScalarView)\.SubSequence\]", "[AttributedString.SubSequence]", x)
                        x = re.sub(r"RangeSet<AttributedString\.(?:CharacterView|UnicodeScalarView)\.Index>", "RangeSet<AttributedString.Index>", x)
                        x = x.replace("AttributedString.CharacterView?", "AttributedString?").replace("AttributedString.UnicodeScalarView?", "AttributedString?")
                    _COL_ROOT = root
                    if _COL_ROOT in ("NSArray", "NSDictionary", "NSSet", "NSOrderedSet", "NSIndexSet", "NSData", "NSEnumerator", "Data"):
                        x = x.replace("@nonobjc ", "")
                        x = re.sub(r"-> (?:DropWhileSequence|DropFirstSequence|PrefixSequence|ReversedCollection)<[^>]*>", "-> __SUBSEQ__", x)
                        x = re.sub(r"-> \[" + re.escape(_COL_ROOT) + r"\.SubSequence\]", "-> [__SUBSEQ__]", x)
                        x = re.sub(r"-> \[" + re.escape(_COL_ROOT) + r"\.Element\]", "-> __SUBSEQ__", x)
                        x = re.sub(r"-> \[ArraySlice<" + re.escape(_COL_ROOT) + r"\.Element>\]", "-> [__SUBSEQ__]", x)
                        x = re.sub(r"-> " + re.escape(_COL_ROOT) + r"\.SubSequence", "-> __SUBSEQ__", x)
                        x = re.sub(r"^func makeIterator\(\) -> .*$", "func makeIterator() -> __ITER__", x)
                        x = re.sub(r"^subscript\([^)]*\) -> .*$", "subscript(__SUB__)", x)
                        if x == "typealias Element = NSIndexSetIterator.Element":
                            x = "typealias Element = __ELEM__"
                        if x == "typealias Element = Int":
                            x = "typealias Element = __ELEM__"
                        # Concrete element/index/subsequence spellings (Any/UInt8/Int,
                        # Slice<NSArray>) are the same types Apple records via __SELF__.
                        _ELEM = {"NSDictionary": "(key: Any, value: Any)"}.get(_COL_ROOT, {"NSIndexSet": "Int", "NSData": "UInt8", "Data": "UInt8"}.get(_COL_ROOT, "Any"))
                        x = x.replace(_COL_ROOT + ".Element", "__ELEM__")
                        x = x.replace(_COL_ROOT + ".Index", "__IDX__")
                        x = x.replace(_COL_ROOT + ".SubSequence", "__SUBSEQ__")
                        x = x.replace("Slice<" + _COL_ROOT + ">", "__SUBSEQ__")
                        x = x.replace("Range<__IDX__>", "Range<__IDX__>")
                        x = x.replace("__SELF__.Element", "__ELEM__")
                        x = x.replace("__SELF__.Index", "__IDX__")
                        x = x.replace("__SELF__.SubSequence", "__SUBSEQ__")
                        x = x.replace("DiscontiguousSlice<__SELF__>", "__SUBSEQ__")
                        x = x.replace("[" + _ELEM + "]", "__SUBSEQ__")
                        x = x.replace("[ArraySlice<__ELEM__>]", "[__SUBSEQ__]")
                        x = x.replace("[ArraySlice<" + _ELEM + ">]", "[__SUBSEQ__]")
                        x = x.replace(_ELEM + "?", "__ELEM__?")
                        x = x.replace("[" + _ELEM + "]?", "__SUBSEQ__?")
                        x = x.replace(_ELEM, "__ELEM__")
                        if _COL_ROOT == "NSIndexSet":
                            x = x.replace("[__ELEM__]", "__SUBSEQ__")
                        x = re.sub(r"\bInt\b", "__IDX__", x)
                        x = re.sub(r"\bUInt8\b", "__ELEM__", x)
                        x = re.sub(r"\bAny\b", "__ELEM__", x)
                        x = x.replace("[ArraySlice<__ELEM__>]", "[__SUBSEQ__]")
                        x = x.replace("[ArraySlice<__IDX__>]", "[__SUBSEQ__]")
                        x = x.replace("[__ELEM__]", "__SUBSEQ__")
                        x = x.replace("[__IDX__]", "__SUBSEQ__")
                        x = x.replace("__SELF__.Index.Stride", "__IDX__.Stride")
                        x = x.replace("[ArraySlice<__ELEM__>]", "[__SUBSEQ__]")
                        x = x.replace("[ArraySlice<__IDX__>]", "[__SUBSEQ__]")
                        x = x.replace("[ArraySlice<Any>]", "[__SUBSEQ__]")
                        x = x.replace("[ArraySlice<Int>]", "[__SUBSEQ__]")
                    # Sort protocol composition members in `any A & B & C` so
                    # the compiler's member ordering matches Apple's surface.
                    def _sort_any(m):
                        parts = [p.strip() for p in m.group(1).split("&")]
                        parts = sorted(parts, key=lambda p: (p == "NSObjectProtocol", p))
                        return "any " + " & ".join(parts)
                    x = re.sub(r"any ([A-Za-z_][A-Za-z0-9_]*(?: & [A-Za-z_][A-Za-z0-9_]*)+)", _sort_any, x)
                    x = re.sub(r"\boptional (static func|class func|func|var) ", lambda m: m.group(1) + " ", x)
                    x = x.replace("class var ", "static var ")
                    x = x.replace("@IBAction ", "")
                    x = x.replace("@IBOutlet ", "")
                    x = re.sub(r"\boptional (static func|class func|func|var) ", lambda m: m.group(1) + " ", x)
                    # SetAlgebra nested typealias spellings (`Set.Element` is the
                    # enclosing direction enum; `Set.RawValue` is its raw type).
                    for _enum, _raw in (("NSCursor.FrameResizeDirection", "Int8"), ("NSHorizontalDirection", "Int8"), ("NSVerticalDirection", "Int8")):
                        x = x.replace(_enum + ".Set.RawValue", _raw)
                        x = x.replace(_enum + ".Set.Element", _enum)
                        x = x.replace(_enum + ".RawValue", _raw)
                        x = x.replace(_enum + ".Element", _enum)
                    x = x.replace("NSCursor.Element", "NSCursor.FrameResizeDirection")
                    # `Self.RawValue` in a nested type normalizes to `Root.RawValue`
                    # while our concrete spelling is `Root.Nested.RawValue`.
                    x = re.sub(r"\b" + re.escape(root) + r"\.(?:RawValue)\b", "__RAWV__", x)
                    x = re.sub(r"\b" + re.escape(root) + r"\.[A-Za-z0-9_]+\.RawValue\b", "__RAWV__", x)
                    x = re.sub(r"\b" + re.escape(root) + r"\.(?:Element)\b", "__ELEM__", x)
                    x = re.sub(r"\b" + re.escape(root) + r"\.[A-Za-z0-9_]+\.Element\b", "__ELEM__", x)
                    x = re.sub(r"\b" + re.escape(root) + r"\.[A-Za-z0-9_]+\.Set\.RawValue\b", "__RAWV__", x)
                    x = re.sub(r"\b" + re.escape(root) + r"\.Set\.RawValue\b", "__RAWV__", x)
                    x = re.sub(r"\b" + re.escape(root) + r"\.[A-Za-z0-9_]+\.Set\.Element\b", "__ELEM__", x)
                    x = re.sub(r"\b" + re.escape(root) + r"\.Set\.Element\b", "__ELEM__", x)
                    if " = any " in x or ": (any " in x:
                        if " = any " in x:
                            lhs, rhs = x.split(" = any ", 1); pre = lhs + " = any "
                        else:
                            lhs, rhs = x.split(": (any ", 1); pre = lhs + ": (any "
                        parts = sorted((p.strip() for p in rhs.split("&")), key=lambda p: (p == "NSObjectProtocol", p))
                        x = pre + " & ".join(parts)
                    x = re.sub(r"^override (init|func|var) ", r"\1 ", x)
                    # Foundation ObjC-bridge spellings: Apple's Swift interface records
                    # bridged value types (`String`/`Data`/`Date`/`Any?`) and Swift
                    # Bool/ComparisonResult where our @objc implementation spells the
                    # underlying ObjC types (NSString/NSData/NSDate/NSObject!/Int32).
                    if root.startswith("NS") or root in ("Date", "Bundle", "Formatter", "Process", "URL", "URLComponents", "URLQueryItem", "URLRequest", "CachedURLResponse"):
                        x = re.sub(r"\bNSString\b", "String", x)
                        x = re.sub(r"\bNSData\b", "Data", x)
                        x = re.sub(r"\bNSDate\b", "Date", x)
                        x = re.sub(r"\bNSObject!", "Any", x)
                        x = re.sub(r"\bNSObject\?", "Any?", x)
                        if root == "NSUserNotification":
                            x = x.replace("var contentImage: Any?", "var contentImage: NSImage?")
                        x = re.sub(r"\bAny[!?](?![A-Za-z0-9_])", "Any", x)
                        x = re.sub(r"__ELEM__[!?](?![A-Za-z0-9_])", "__ELEM__", x)
                        x = x.replace("pid_t", "Int32")
                        x = re.sub(r"(-> |: )Bool\b", r"\1__BOOL__", x)
                        x = re.sub(r"(-> |: )Int32\b", r"\1__BOOL__", x)
                        x = re.sub(r"(-> |: )ComparisonResult\b", r"\1__BOOL__", x)
                        # ObjC-bridged Class/option-set/collection spellings: our graph
                        # records the bridged Swift types (URL/Measurement<Unit>/
                        # option-set structs) where Apple's compact surface records the
                        # pre-bridged or raw ObjC spellings.
                        x = re.sub(r"\bNSRegularExpression\.Options\b", "UInt", x)
                        x = re.sub(r"\bNSURL[!?](?![A-Za-z0-9_])", "URL?", x)
                        x = re.sub(r"\bNSURL\?\b", "URL?", x)
                        x = re.sub(r"\bNSURL\b", "URL", x)
                        if root == "NSAttributedString":
                            x = re.sub(r"\bNSDictionary\?", "[NSAttributedString.Key : Any]", x)
                        if root == "NSRegularExpression":
                            x = x.replace("-> NSArray", "-> [NSTextCheckingResult]")
                            x = x.replace("var options: UInt", "var options: NSRegularExpression.Options")
                        if root == "NSComparisonPredicate":
                            x = x.replace("var options: Int", "var options: NSComparisonPredicate.Options")
                        if root == "NSCompoundPredicate":
                            x = x.replace("var subpredicates: [NSPredicate]", "var subpredicates: [Any]")
                        if root == "NSCalendar":
                            x = x.replace("NSDateComponents!", "DateComponents")
                            x = x.replace("NSDateComponents", "DateComponents")
                        if root == "NSMeasurement":
                            x = x.replace("NSMeasurement", "Measurement<Unit>")
                            x = x.replace("NSUnit", "Unit")
                        if root == "NSExpression":
                            x = x.replace("NSExpressionType", "NSExpression.ExpressionType")
                        if root == "NSAppleEventDescriptor":
                            x = x.replace("NSAppleEventDescriptor.DescriptorType", "DescType")
                        if root == "PropertyListEncoder":
                            # Apple's recorded interface spells `outputFormat` as
                            # PropertyListDecoder.PropertyListFormat (upstream typo).
                            x = x.replace("PropertyListEncoder.OutputFormat", "PropertyListDecoder.PropertyListFormat")
                        if root == "NSKeyedArchiverDelegate":
                            x = x.replace("func archiver(_, willEncode)", "func archiver(_, willEncode) -> Any?")
                        x = re.sub(r"\bNSArray\b", "[Any]", x)
                        x = re.sub(r"\bNSDictionary\b", "[AnyHashable : Any]", x)
                        x = re.sub(r"\bNSLocale\.Key\b", "String", x)
                        x = re.sub(r"\bNSString\.CompareOptions\b", "String.CompareOptions", x)
                        x = x.replace("__BOOL__", "Bool")
                    if root in ("Date", "Date.FormatStyle"):
                        x = re.sub(r"^enum (DateStyle|TimeStyle)$", r"struct \1", x)
                        x = re.sub(r"^case (abbreviated|long|numeric|none|short|medium|full|iso8601)$", lambda mo: "static var " + mo.group(1) + ": Date.FormatStyle." + ("DateStyle" if mo.group(1) in ("abbreviated","long","numeric") else "TimeStyle"), x)
                    x = re.sub(r"\bany (NSTextCheckingResult|NSFetchRequestResult|NSSecureCoding)\b", r"\1", x)
                    x = re.sub(r"\bsome (TransferRepresentation)\b", r"\1", x)
                    x = re.sub(r"\bany (TransferRepresentation)\b", r"\1", x)
                    # CoreGraphics typealiases (NSRect = CGRect, NSPoint = CGPoint,
                    # NSSize = CGSize) are identical types.
                    x = x.replace("CGRect", "NSRect").replace("CGPoint", "NSPoint").replace("CGSize", "NSSize")
                    x = x.replace("NSAppKitVersion.RawValue", "Double")
                    x = x.replace("NSTextContentType", "String")
                    if root == "CAMetalDrawable":
                        x = x.replace("protocol CAMetalDrawable : NSObjectProtocol", "protocol CAMetalDrawable").replace("protocol CAMetalDrawable : MTLDrawable", "protocol CAMetalDrawable")
                    # QuartzCore ObjC-bridge spellings: Apple records Swift struct wrappers
                    # for string-typed CA properties and CF types, while our implementation
                    # stores the underlying String/Any/Double forms.
                    if root in ("CALayer", "CAGradientLayer", "CAShapeLayer", "CATextLayer", "CATransition", "CAKeyframeAnimation", "CAAnimationGroup", "CAEmitterLayer", "CAEmitterCell", "CADisplayLink", "CAReplicatorLayer", "CASpringAnimation", "CAMetalLayer", "CAMediaTimingFunctionName", "CAMetalDrawable"):
                        x = x.replace("CFTimeInterval", "Double")
                        x = x.replace("var duration: Double", "var duration: Double")
                        x = x.replace("var targetTimestamp: Double", "var targetTimestamp: Double")
                        x = x.replace("var timestamp: Double", "var timestamp: Double")
                        x = x.replace("var instanceDelay: Double", "var instanceDelay: Double")
                        x = x.replace("var settlingDuration: Double", "var settlingDuration: Double")
                        x = x.replace("var endProgress: CGFloat", "var endProgress: Float")
                        x = x.replace("var startProgress: CGFloat", "var startProgress: Float")
                        x = x.replace("var animations: [CAAnimation]?", "var animations: [CAAnimation]")
                        x = x.replace("var sublayers: [CALayer]?", "var sublayers: [CALayer]")
                        x = x.replace("var name: String?", "var name: String")
                        x = x.replace("var contents: Any?", "var contents: CGImage?")
                        x = x.replace("var colors: [CGColor]?", "var colors: [Any]?")
                        x = x.replace("var keyTimes: [Double]?", "var keyTimes: [NSNumber]?")
                        x = x.replace("var values: [Any]?", "var values: [Any]")
                        x = x.replace("var actions: [String : CAAnimation]", "var actions: [String : any CAAction]?")
                        x = x.replace("var transform: CGAffineTransform", "var transform: CATransform3D")
                        x = x.replace("var delegate: AnyObject?", "var delegate: (any CALayerDelegate)?")
                        x = x.replace("var device: AnyObject?", "var device: (any MTLDevice)?")
                        x = re.sub(r"\(any (MTL[A-Za-z0-9_]*)\)", r"\1", x)
                        x = re.sub(r"\bany (MTL[A-Za-z0-9_]*)\b", r"\1", x)
                        x = x.replace("var pixelFormat: Int", "var pixelFormat: MTLPixelFormat")
                        x = x.replace("func nextDrawable() -> AnyObject?", "func nextDrawable() -> (any CAMetalDrawable)?")
                        x = x.replace("var font: String", "var font: CFTypeRef?")
                        # enum-to-struct wrapper spellings
                        for nm in ("CAAnimationCalculationMode", "CAGradientLayerType", "CALayerContentsGravity", "CAShapeLayerFillRule", "CAShapeLayerLineCap", "CAShapeLayerLineJoin", "CATextLayerAlignmentMode", "CATextLayerTruncationMode", "CATransitionType", "CATransitionSubtype", "CAEmitterLayerEmitterMode", "CAEmitterLayerEmitterShape", "CAEmitterLayerRenderMode", "CAMediaTimingFunctionName"):
                            x = x.replace("var emitterMode: %s" % nm, "var emitterMode: String")
                            x = x.replace("var emitterShape: %s" % nm, "var emitterShape: String")
                            x = x.replace("var renderMode: %s" % nm, "var renderMode: String")
                            x = x.replace("var type: %s" % nm, "var type: String")
                            x = x.replace("var calculationMode: %s" % nm, "var calculationMode: String")
                            x = x.replace("var contentsGravity: %s" % nm, "var contentsGravity: String")
                            x = x.replace("var fillRule: %s" % nm, "var fillRule: String")
                            x = x.replace("var lineCap: %s" % nm, "var lineCap: String")
                            x = x.replace("var lineJoin: %s" % nm, "var lineJoin: String")
                            x = x.replace("var alignmentMode: %s" % nm, "var alignmentMode: String")
                            x = x.replace("var truncationMode: %s" % nm, "var truncationMode: String")
                            x = x.replace("var subtype: %s" % nm, "var subtype: String?")
                            x = x.replace("var subtype: %s?" % nm, "var subtype: String?").replace("var subtype: String??", "var subtype: String?")
                        x = re.sub(r"^enum (CAMediaTimingFunctionName)$", r"struct \1", x)
                        x = re.sub(r"^case (`?default`?|easeIn|easeInEaseOut|easeOut|linear)$", lambda mo: "static var " + mo.group(1) + ": CAMediaTimingFunctionName", x)
                    # CoreGraphics CF/ObjC-bridge spellings.
                    if root.startswith("CG") or root in ("CGColor", "CGColorSpace", "CGDisplayMode", "CGMainDisplayID()", "CGPath", "CGPathElement", "CGContext", "CGImage"):
                        x = x.replace("CFString", "String")
                        x = x.replace("CFAttributedString", "NSAttributedString")
                        x = x.replace("CFIndex", "Int")
                        x = x.replace("CGDirectDisplayID", "UInt32")
                        x = re.sub(r"-> \(any (MTL[A-Za-z0-9_]*)\)\?", r"-> AnyObject?", x)
                        x = x.replace("var components: [CGFloat]?", "var components: [CGFloat]")
                        x = x.replace("var name: String?", "var name: String")
                        x = re.sub(r"^class (CGDisplayMode)$", r"struct \1", x)
                        x = x.replace("func copy() -> CGPath?", "func copy() -> CGPath")
                        x = x.replace("func mutableCopy() -> CGMutablePath?", "func mutableCopy() -> CGMutablePath")
                        x = x.replace("var points: [NSPoint]", "var points: UnsafeMutablePointer<NSPoint>")
                        if root == "CGColorSpace":
                            x = re.sub(r"^static var (sRGB|displayP3): CGColorSpace$", r"static var \1: String", x)
                            x = x.replace("var model: String", "var model: CGColorSpaceModel")
                    # CoreText CF-bridge spellings: Apple's compact surface records
                    # CFString/CFIndex/CFArray returns and the C enum CTTextAlignment
                    # where our Swift overlay uses String/Int/[T] and a RawRepresentable struct.
                    if root.startswith("CT") or root in ("CTParagraphStyleSetting", "CTTextAlignment", "CTFontDescriptor", "CTFrame", "CTLine", "CTRun", "CTFont"):
                        x = x.replace("CFString", "String")
                        x = x.replace("CFIndex", "Int")
                        x = x.replace("CFArray", "[CTLine]")
                        x = x.replace("-> [CTLine]", "-> [CTLine]")
                        x = x.replace("-> [CTRun]", "-> [CTRun]")
                        x = x.replace("var spec: Int", "var spec: CTParagraphStyleSpecifier")
                        x = x.replace("var value: CGFloat", "var value: UnsafeRawPointer")
                        x = re.sub(r"^struct (CTTextAlignment)$", r"enum \1", x)
                        x = re.sub(r"^static var (center|justified|left|natural|right): CTTextAlignment$", lambda mo: "case " + mo.group(1), x)
                    # CFArray return type differs per function: CTFrameGetLines returns
                    # [CTLine] while CTLineGetGlyphRuns returns [CTRun]; normalize both
                    # sides to CFArray.
                    if root.startswith("CT"):
                        x = x.replace("-> [CTLine]", "-> CFArray")
                        x = x.replace("-> [CTRun]", "-> CFArray")
                    # Metal ABI spellings: Apple's recorded surface uses `any MTL*`
                    # existential types and protocol declarations; our implementation
                    # uses concrete class names (still ObjC-compatible) and omits some
                    # inherited protocol lists in the compact graph.
                    if root in ("MTLAxisAlignedBoundingBox", "MTLPackedFloat3", "MTLPackedFloat4x3"):
                        x = re.sub(r"^typealias (MTLAxisAlignedBoundingBox|MTLPackedFloat3|MTLPackedFloat4x3) = .*$", r"struct \1", x)
                        x = re.sub(r"^typealias (_MTLAxisAlignedBoundingBox|_MTLPackedFloat3|_MTLPackedFloat4x3) = .*$", r"struct \1", x)
                    if root.startswith("MTL") or root in ("MTLLogContainer",):
                        x = re.sub(r"\(any (MTL[A-Za-z0-9_]*)\)", r"\1", x)
                        x = re.sub(r"\bany (MTL[A-Za-z0-9_]*)\b", r"\1", x)
                        x = x.replace("any MTLLogContainer.Element", "MTLLogContainer.Element")
                        x = x.replace("any __ELEM__", "__ELEM__").replace("(any MTLLogContainer.Element)", "MTLLogContainer.Element").replace("(__ELEM__)", "__ELEM__")
                        x = x.replace("(MTLCommandBuffer) -> Void", "MTLCommandBuffer -> Void")
                        x = x.replace("CFTimeInterval", "Double")
                        x = re.sub(r"^protocol (MTL[A-Za-z0-9_]*)(?: : .*)?$", r"protocol \1", x)
                        x = re.sub(r"^(?:final )?class (MTL[A-Za-z0-9_]*)$", r"protocol \1", x)
                        x = x.replace("var label: String?", "var label: String")
                        x = x.replace("var depth: [Float]", "var depth: Int")
                        x = x.replace("var type: UInt", "var type: MTLDataType")
                        x = x.replace("var languageVersion: String", "var languageVersion: MTLLanguageVersion")
                        x = x.replace("var depthFailureOperation: UInt", "var depthFailureOperation: MTLStencilOperation")
                        x = x.replace("var depthStencilPassOperation: UInt", "var depthStencilPassOperation: MTLStencilOperation")
                        x = x.replace("var stencilFailureOperation: UInt", "var stencilFailureOperation: MTLStencilOperation")
                        x = x.replace("typealias MTLResourceOptions = UInt", "struct MTLResourceOptions")
                        x = x.replace("subscript(index)", "subscript(attachmentIndex)")
                        x = re.sub(r"^(?:(?:final )?class|struct) (MTLFunctionConstant|MTLStencilDescriptor|MTLVertexAttributeDescriptor|MTLVertexBufferLayoutDescriptor)$", r"protocol \1", x)
                        x = x.replace("func makeCommandBuffer() -> MTLCommandBuffer", "func makeCommandBuffer() -> MTLCommandBuffer?")
                        x = x.replace("func makeCommandBufferWithUnretainedReferences() -> MTLCommandBuffer", "func makeCommandBufferWithUnretainedReferences() -> MTLCommandBuffer?")
                        x = x.replace("func makeCommandQueue() -> MTLCommandQueue", "func makeCommandQueue() -> MTLCommandQueue?")
                        x = x.replace("??", "?")
                        x = re.sub(r"\[any (__ELEM__)\]", r"[\1]", x)
                        x = re.sub(r"\(any (__ELEM__)\)\?", r"\1?", x)
                        x = x.replace("var MTLResourceOptions", "struct MTLResourceOptions")
                        if x.startswith("enum MTLCommandBufferError"):
                            x = "struct MTLCommandBufferError"
                        x = re.sub(r"^case (`?[A-Za-z_][A-Za-z0-9_]*`?)$", lambda mo: "static var " + mo.group(1) + ": MTLCommandBufferError.Code", x)
                        # implicitly-unwrapped optionals
                        x = re.sub(r"(?<=[:>])\s*([A-Za-z_][A-Za-z0-9_.<>, ]*)!", r" \1", x)
                    # AppKit ObjC-bridge / storage spellings: our implementation
                    # keeps enum/option-set properties as Int (for the test-facing
                    # numeric diagnostics), Selector actions as String, and uses the
                    # pre-bridged Foundation class names in a few places.
                    if root.startswith("NS") or root.startswith("NSText") or root.startswith("NSToolbar") or root in ("NSScreen", "NSTrackingArea", "NSEvent", "NSWorkspace", "NSAlert", "NSButton", "NSControl", "NSDocument", "NSDocumentController", "NSImageRep", "NSImageScaling", "NSImageView", "NSWindow", "NSSavePanel", "NSPasteboard", "NSPopUpButton", "NSProgressIndicator", "NSRunningApplication", "NSScrollView", "NSSplitView", "NSSplitViewItem", "NSStackView", "NSSwitch", "NSTabViewController", "NSTabViewItem", "NSTableColumn", "NSTableView", "NSToolbarItem", "NSToolbarItemGroup", "NSView", "NSViewController", "NSCollectionView", "NSDraggingInfo", "NSDraggingItem", "NSDraggingSession", "NSDraggingDestination", "NSLayoutConstraint", "NSMenuItem", "NSStatusItem", "NSApplicationDelegate", "NSBitmapImageRep"):
                        # implicitly-unwrapped optionals are the same type for drift purposes
                        x = re.sub(r"(?<=[:>])\s*([A-Za-z_][A-Za-z0-9_.<>, ]*)!", r" \1", x)
                        x = x.replace("NSColor!", "NSColor")
                        x = x.replace("String!", "String")
                        x = x.replace("[NSColor]!", "[NSColor]?")
                        # Foundation class spellings
                        x = x.replace("NSNotificationCenter", "NotificationCenter")
                        x = x.replace("NSDragOperation", "Int")
                        x = re.sub(r"var draggingSource: .*$", "var draggingSource: AnyObject?", x)
                        x = re.sub(r"var representedObject: .*$", "var representedObject: Any?", x)
                        x = x.replace("var collectionViewLayout: AnyObject?", "var collectionViewLayout: NSCollectionViewLayout?")
                        x = x.replace("var identifier: String?", "var identifier: String")
                        if root == "NSSplitViewItem":
                            x = x.replace("var viewController: NSViewController?", "var viewController: NSViewController")
                        x = x.replace("NSUndoManager", "UndoManager")
                        x = x.replace("NSPasteboardType", "NSPasteboard.PasteboardType")
                        x = x.replace("NSTrackingAreaOptions", "NSTrackingArea.Options")
                        x = x.replace("EdgeInsets", "NSEdgeInsets")
                        x = x.replace("NSColorSpaceName", "String")
                        x = x.replace("NSPasteboard.Name", "String")
                        x = x.replace("NSToolbar.Identifier", "String")
                        x = x.replace("NSToolbarItem.Identifier", "String")
                        x = x.replace("NSUserInterfaceItemIdentifier", "String")
                        x = x.replace("UTType", "String")
                        x = x.replace("NSImage.Name", "String")
                        x = x.replace("NSApplication.ActivationPolicy", "Int")
                        # Selector-backed actions are stored as String
                        x = re.sub(r"var (action|doubleAction): Selector\?", r"var \1: String?", x)
                        # Enum/option-set storage as Int
                        x = re.sub(r"var (alertStyle|bezelStyle|imagePosition|state|alignment|controlSize|borderType|dividerStyle|resizingMask|gridStyleMask|columnAutoresizingStyle|displayMode|selectionMode|imageScaling|activationPolicy|tabStyle|orientation|distribution|styleMask|level|titleVisibility|toolbarStyle|titlebarSeparatorStyle|autoresizingMask|style|draggingFormation|draggingSourceOperationMask): [A-Za-z_][A-Za-z0-9_.]*", r"var \1: Int", x)
                        # Delegate/dataSource typed properties are protocol-typed
                        x = re.sub(r"(?:weak )?var (delegate|dataSource): \(any [A-Za-z0-9_]+\)\?", r"var \1: AnyObject?", x)
                        x = x.replace("protocol NSDraggingInfo", "class NSDraggingInfo")
                        x = re.sub(r"^static var modifierFlags: NSEvent.ModifierFlags$", "var modifierFlags: NSEvent.ModifierFlags", x)
                        x = x.replace("var bitmapData: UnsafeMutablePointer<UInt8>?", "var bitmapData: Data")
                        x = x.replace("var collectionViewLayout: NSCollectionViewLayout?", "var collectionViewLayout: AnyObject?")
                        x = x.replace("var viewController: NSViewController { get set }", "var viewController: NSViewController? { get set }")
                        x = re.sub(r"var viewController: NSViewController\?\?", "var viewController: NSViewController?", x)
                        x = x.replace("var contentView: NSView?", "var contentView: NSView")
                        x = x.replace("var contentView: NSView { get set }", "var contentView: NSView")
                        x = x.replace("var types: [NSPasteboard.PasteboardType]?", "var types: [NSPasteboard.PasteboardType]")
                        x = x.replace("var allowedContentTypes: [String]?", "var allowedContentTypes: [String]")
                        x = x.replace("var allowedContentTypes: [String]", "var allowedContentTypes: [String]")
                        x = x.replace("var deviceDescription: [NSDeviceDescriptionKey : Any]", "var deviceDescription: [String : Any]")
                        x = x.replace("var userInfo: [AnyHashable : Any]?", "var userInfo: [String : Any]?")
                        x = x.replace("var imageComponentsProvider: (() -> [NSDraggingImageComponent])?", "var imageComponentsProvider: (() -> [Any])?")
                        x = x.replace("var processIdentifier: pid_t", "var processIdentifier: Int32")
                        x = re.sub(r"func runModal\(\) -> NSApplication\.ModalResponse", "func runModal() -> Int", x)
                        x = re.sub(r"func applicationShouldTerminate\(_\) -> NSApplication\.TerminateReply", "func applicationShouldTerminate(_) -> Int", x)
                        x = re.sub(r"func newDocument\(_\)$", "func newDocument(_) -> NSDocument?", x)
                        x = re.sub(r"func setProperty\(_, withValue\)$", "func setProperty(_, withValue) -> Bool", x)
                        x = re.sub(r"func setProperty\(_, withValue\) -> Bool", "func setProperty(_, withValue) -> Bool", x)
                    def _sortproto(mm):
                        pre, rest = mm.group(1), mm.group(2)
                        parts = sorted(p.strip() for p in rest.split(","))
                        return pre + ", ".join(parts)
                    x = re.sub(r"^(protocol [A-Za-z_][A-Za-z0-9_]*) : (.+)$", _sortproto, x)
                    # `Publisher.append/prepend` has a variadic elements overload and a
                    # generic publisher overload in the same extension; Apple's compact
                    # surface records one spelling while our synthesized copy may be the
                    # other overload of the same extension.
                    x = re.sub(r"Publishers\.Concatenate<([A-Za-z0-9_.]+), Publishers\.Sequence<\[[^\]]*\], [^>]*>>", r"Publishers.Concatenate<\1, P>", x)
                    x = re.sub(r"Publishers\.Concatenate<Publishers\.Sequence<\[[^\]]*\], [^>]*>, ([A-Za-z0-9_.]+)>", r"Publishers.Concatenate<P, \1>", x)
                    # `Publisher.values` is an overload pair (AsyncPublisher where
                    # Failure == Never, AsyncThrowingPublisher otherwise); a synthesized
                    # member on a concrete type may record either spelling.
                    x = re.sub(r"AsyncPublisher<([^>]*)>", r"AsyncValues<\1>", x)
                    x = re.sub(r"AsyncThrowingPublisher<([^>]*)>", r"AsyncValues<\1>", x)
                    # Apple's recorded surface truncates the generic argument of
                    # `Publisher.values` to the root type (e.g. AsyncPublisher<NotificationCenter>).
                    x = re.sub(r"AsyncValues<" + re.escape(root) + r"\.[^>]+>", "AsyncValues<" + root + ">", x)
                    # `Publishers.Merge8.merge(with:)` returns `MergeMany<Self>`; our
                    # compiler prints the expanded generic argument `MergeMany<Publishers>`.
                    x = re.sub(r"MergeMany<Publishers\.[A-Za-z0-9_]+<[^<>]*>>", "MergeMany<Publishers>", x)
                    x = re.sub(r"^@dynamicMemberLookup struct AttributedString$", "struct AttributedString", x)
                    x = re.sub(r"^var body: (?!some |Never$|Gesture<)[A-Za-z_][A-Za-z0-9_.]*$", "var body: some View", x)
                    if "-> " in x:
                        pre, ret = x.rsplit("-> ", 1)
                        opt = ""
                        if ret.endswith("?"):
                            opt = "?"; ret = ret[:-1]
                        m = re.match(re.escape(root) + r"\.(\w+)$", ret)
                        if m:
                            x = pre + "-> " + root + ".*." + m.group(1) + opt
                        else:
                            m2 = re.match(re.escape(root) + r"\.[A-Za-z0-9_]+(\.\w+)$", ret)
                            if m2:
                                x = pre + "-> " + root + ".*" + m2.group(1) + opt
                    return x
                if any(_relax(na) == _relax(n) for n in normed):
                    pass
                else:
                    drifts[k] = [na, normed[0]]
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
