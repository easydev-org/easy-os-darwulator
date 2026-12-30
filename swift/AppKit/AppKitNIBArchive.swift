// P1.0: minimal NIBArchive reader for storyboard main-menu nibs.
//
// Apple compiles Main.storyboardc/MainMenu.nib to the NIBArchive binary
// format: "NIBArchive" + u32 1 + u32 9 + 4 (count, offset) pairs for
// objects / keys / values / class names, all integers varint-coded.
// We decode it into a small object graph and turn the NSMenu / NSMenuItem
// objects into real NSMenu instances, and NSNibOutletConnector objects into
// `setValue:forKey:` calls on the connected target (e.g. NSApplication's
// `delegate` outlet -> the app's AppDelegate custom object).
//
// Scope: the subset used by main-menu nibs (menus, items, separators, key
// equivalents, actions, submenus, custom objects, class swappers, outlet
// connectors).  View/control archives are not decoded (P1.0 non-goal).

import Foundation

@_silgen_name("dw_fs_exists")
private func _dwNibFsExists(_ path: UnsafePointer<CChar>?) -> Int32
@_silgen_name("getenv")
private func _dwNibGetenv(_ name: UnsafePointer<CChar>?) -> UnsafePointer<CChar>?
@_silgen_name("dw_objc_alloc_init")
private func _dwNibObjcAllocInit(_ cls: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer?
@_silgen_name("dw_objc_find_class_suffix")
private func _dwNibObjcFindClassSuffix(_ suffix: UnsafePointer<CChar>?) -> UnsafeMutableRawPointer?

/// Decoded value from a NIBArchive values table.
enum _NibValue {
    case int(Int64)
    case bool(Bool)
    case float(Double)
    case bytes([UInt8])
    case string(String)
    case object(Int)
    case null
}

/// Decoded object from the objects table.
struct _NibObject {
    var classIndex: Int
    var values: [(key: String, value: _NibValue)]
    func value(_ key: String) -> _NibValue? {
        for kv in values where kv.key == key { return kv.value }
        return nil
    }
    func string(_ key: String) -> String? {
        switch value(key) {
        case .string(let s)?: return s
        case .bytes(let b)?: return String(decoding: b, as: UTF8.self)
        default: return nil
        }
    }
    func objectRef(_ key: String) -> Int? {
        if case .object(let o)? = value(key) { return o }
        return nil
    }
}

/// Parsed NIBArchive.
final class _NibArchive {
    var objects: [_NibObject] = []
    var classNames: [String] = []

    func className(_ i: Int) -> String { i >= 0 && i < classNames.count ? classNames[i] : "" }
    func object(_ i: Int) -> _NibObject? { i >= 0 && i < objects.count ? objects[i] : nil }
    func objectClass(_ i: Int) -> String {
        guard let o = object(i) else { return "" }
        return className(o.classIndex)
    }
    /// Follow an NSString/NSLocalizableString/NSMutableString object to its text.
    func text(_ i: Int?) -> String? {
        guard let i, let o = object(i) else { return nil }
        let cls = className(o.classIndex)
        if cls == "NSString" || cls == "NSMutableString" || cls == "NSLocalizableString" {
            return o.string("NS.bytes") ?? ""
        }
        if cls == "NSCustomResource" { return o.string("NSResourceName") }
        return nil
    }

    private static func readVarint(_ d: [UInt8], _ i: inout Int) -> Int {
        var v = 0, shift = 0
        while i < d.count {
            let b = Int(d[i]); i += 1
            v |= (b & 0x7f) << shift
            if (b & 0x80) != 0 { return v }
            shift += 7
            if shift > 56 { break }
        }
        return v
    }
    private static func u32(_ d: [UInt8], _ off: Int) -> Int {
        if off + 4 > d.count { return 0 }
        return Int(d[off]) | (Int(d[off + 1]) << 8) | (Int(d[off + 2]) << 16) | (Int(d[off + 3]) << 24)
    }

    static func parse(_ data: Data) -> _NibArchive? {
        let d = [UInt8](data)
        if d.count < 50 { return nil }
        if String(decoding: d[0..<10], as: UTF8.self) != "NIBArchive" { return nil }
        let objCount = u32(d, 18), objOff = u32(d, 22)
        let keyCount = u32(d, 26), keyOff = u32(d, 30)
        let valCount = u32(d, 34), valOff = u32(d, 38)
        let clsCount = u32(d, 42), clsOff = u32(d, 46)
        let a = _NibArchive()
        // keys
        var keys: [String] = []
        var i = keyOff
        for _ in 0..<keyCount {
            let n = readVarint(d, &i)
            if i + n > d.count { return nil }
            keys.append(String(decoding: d[i..<(i + n)], as: UTF8.self))
            i += n
        }
        // class names
        i = clsOff
        for _ in 0..<clsCount {
            let n = readVarint(d, &i)
            let extra = readVarint(d, &i)
            i += extra * 4
            if i + n > d.count { return nil }
            var s = String(decoding: d[i..<(i + n)], as: UTF8.self)
            while s.hasSuffix("\0") { s.removeLast() }
            a.classNames.append(s)
            i += n
        }
        // values
        var vals: [(key: String, value: _NibValue)] = []
        i = valOff
        for _ in 0..<valCount {
            let ki = readVarint(d, &i)
            if i >= d.count { return nil }
            let t = d[i]; i += 1
            let key = ki >= 0 && ki < keys.count ? keys[ki] : ""
            var v: _NibValue = .null
            switch t {
            case 0: v = .int(Int64(Int8(bitPattern: d[i]))); i += 1
            case 1:
                let x = Int16(bitPattern: UInt16(d[i]) | (UInt16(d[i + 1]) << 8)); v = .int(Int64(x)); i += 2
            case 2:
                let x = Int32(bitPattern: UInt32(d[i]) | (UInt32(d[i + 1]) << 8) | (UInt32(d[i + 2]) << 16) | (UInt32(d[i + 3]) << 24))
                v = .int(Int64(x)); i += 4
            case 3:
                var x: UInt64 = 0
                for k in 0..<8 { x |= UInt64(d[i + k]) << (8 * k) }
                v = .int(Int64(bitPattern: x)); i += 8
            case 4: v = .bool(true)
            case 5: v = .bool(false)
            case 6:
                let bits = UInt32(d[i]) | (UInt32(d[i + 1]) << 8) | (UInt32(d[i + 2]) << 16) | (UInt32(d[i + 3]) << 24)
                v = .float(Double(Float(bitPattern: bits))); i += 4
            case 7:
                var x: UInt64 = 0
                for k in 0..<8 { x |= UInt64(d[i + k]) << (8 * k) }
                v = .float(Double(bitPattern: x)); i += 8
            case 8:
                let n = readVarint(d, &i)
                if i + n > d.count { return nil }
                v = .bytes(Array(d[i..<(i + n)])); i += n
            case 9: v = .null
            case 10:
                let x = u32(d, i); v = .object(x); i += 4
            default: v = .null
            }
            if i > d.count { return nil }
            vals.append((key: key, value: v))
        }
        // objects
        i = objOff
        for _ in 0..<objCount {
            let ci = readVarint(d, &i)
            let vi = readVarint(d, &i)
            let n = readVarint(d, &i)
            if vi + n > vals.count || vi < 0 { return nil }
            a.objects.append(_NibObject(classIndex: ci, values: Array(vals[vi..<(vi + n)])))
        }
        return a
    }
}

extension NSApplication {
    /// Decode `Main.storyboardc/MainMenu.nib` (if present in the main bundle)
    /// and build the app's main menu + wire the `delegate` outlet to the
    /// archive's AppDelegate custom object.  Returns true when a main menu
    /// was installed from the nib.
    @discardableResult
    public func _dwLoadMainMenuNib() -> Bool {
        let bundle = NSBundle.mainBundle()
        let res = bundle.resourcePath ?? ""
        let contents = bundle.bundlePath + "/Contents/Resources"
        var candidates = [
            res + "/Base.lproj/Main.storyboardc/MainMenu.nib",
            contents + "/Base.lproj/Main.storyboardc/MainMenu.nib",
            res + "/Main.storyboardc/MainMenu.nib",
        ]
        // NSBundle.mainBundle() derives the bundle root from dw_argv(0) (the
        // launcher path); the real guest executable is exported by the runner
        // in DW_GUEST_EXE, so resolve its .../Contents/Resources too.
        if let g = _dwNibGetenv("DW_GUEST_EXE") {
            let exe = String(cString: g)
            if let r = exe.range(of: "/Contents/MacOS/") {
                let app = String(exe[..<r.lowerBound])
                candidates.insert(app + "/Contents/Resources/Base.lproj/Main.storyboardc/MainMenu.nib", at: 0)
            }
        }
        var data: Data? = nil
        for p in candidates {
            if p.withCString({ _dwNibFsExists($0) }) != 0 {
                data = try? Data(contentsOf: URL(fileURLWithPath: p))
                if data != nil { break }
            }
        }
        guard let d = data, let arc = _NibArchive.parse(d) else { return false }

        // ---- build menus (object index -> NSMenu) ----
        var menus: [Int: NSMenu] = [:]
        var menuItems: [Int: NSMenuItem] = [:]
        var visiting = Set<Int>()

        func buildMenu(_ idx: Int) -> NSMenu? {
            if let m = menus[idx] { return m }
            guard let o = arc.object(idx), arc.className(o.classIndex) == "NSMenu" else { return nil }
            if visiting.contains(idx) { return nil }
            visiting.insert(idx)
            let m = NSMenu(title: arc.text(o.objectRef("NSTitle")) ?? "")
            menus[idx] = m
            if let itemsRef = o.objectRef("NSMenuItems"),
               let arr = arc.object(itemsRef) {
                for (_, v) in arr.values {
                    if case .object(let mi) = v, let item = buildItem(mi) {
                        m.addItem(item)
                    }
                }
            }
            visiting.remove(idx)
            return m
        }

        func buildItem(_ idx: Int) -> NSMenuItem? {
            if let it = menuItems[idx] { return it }
            guard let o = arc.object(idx), arc.className(o.classIndex) == "NSMenuItem" else { return nil }
            let title = arc.text(o.objectRef("NSTitle")) ?? ""
            let action = arc.text(o.objectRef("NSAction"))
            let key = arc.text(o.objectRef("NSKeyEquiv")) ?? ""
            if let subRef = o.objectRef("NSSubmenu"), let sub = buildMenu(subRef) {
                let it = NSMenuItem(title: title, action: action, keyEquivalent: key)
                it.submenu = sub
                menuItems[idx] = it
                return it
            }
            // Separator: no title, no action, no key equivalent and the
            // "NSIsSeparator" flag / empty NSTitle with NSIsDisabled present.
            let isSep = (title.isEmpty && action == nil && key.isEmpty)
            if isSep {
                let it = NSMenuItem.separator()
                menuItems[idx] = it
                return it
            }
            let it = NSMenuItem(title: title, action: action, keyEquivalent: key)
            if let mask = o.value("NSKeyEquivModMask"), case .int(let mv) = mask {
                it.keyEquivalentModifierMask = NSEvent.ModifierFlags(rawValue: UInt(mv))
            }
            if let dis = o.value("NSIsDisabled"), case .bool(let b) = dis, b { it.isEnabled = false }
            menuItems[idx] = it
            return it
        }

        // The main menu is the NSMenu whose NSName is "_NSMainMenu" (or the
        // first NSMenu with items and no parent item).
        var mainIdx: Int? = nil
        for (i, o) in arc.objects.enumerated() where arc.className(o.classIndex) == "NSMenu" {
            if arc.text(o.objectRef("NSName")) == "_NSMainMenu" { mainIdx = i; break }
        }
        if mainIdx == nil {
            for (i, o) in arc.objects.enumerated() where arc.className(o.classIndex) == "NSMenu" {
                if o.objectRef("NSMenuItems") != nil { mainIdx = i; break }
            }
        }
        guard let mi = mainIdx, let mainMenu = buildMenu(mi) else { return false }

        // ---- outlet connectors: NSSource -> NSDestination with NSLabel ----
        // We resolve each connector to an object: NSApplication (the
        // NSClassSwapper with NSClassName NSApplication), the archive's
        // AppDelegate (NSClassSwapper with NSClassName *_AppDelegate), or a
        // menu/menu item built above.
        var appObject: AnyObject? = nil
        var delegateObj: AnyObject? = nil
        var classSwappers: [Int: String] = [:]
        for (i, o) in arc.objects.enumerated() where arc.className(o.classIndex) == "NSClassSwapper" {
            let cn = arc.text(o.objectRef("NSClassName")) ?? ""
            classSwappers[i] = cn
            if cn == "NSApplication" { appObject = self }
        }
        // AppDelegate custom object: either the class swapper directly or a
        // NSCustomObject whose NSClassName points at a swapper/class name.
        for (i, cn) in classSwappers where cn.hasSuffix("AppDelegate") && !cn.hasPrefix("NS") {
            if let raw = _dwInstantiateClass(cn) {
                delegateObj = raw
                classSwappers[i] = cn
            }
        }
        if delegateObj == nil {
            if let cls = "AppDelegate".withCString({ _dwNibObjcFindClassSuffix($0) }) {
                if let raw = _dwNibObjcAllocInit(cls) {
                    delegateObj = Unmanaged<AnyObject>.fromOpaque(UnsafeRawPointer(raw)).takeUnretainedValue()
                }
            }
        }

        func resolve(_ idx: Int?) -> AnyObject? {
            guard let idx else { return nil }
            if let o = arc.object(idx) {
                let cls = arc.className(o.classIndex)
                if cls == "NSClassSwapper" {
                    let cn = classSwappers[idx] ?? (arc.text(o.objectRef("NSClassName")) ?? "")
                    if cn == "NSApplication" { return self }
                    if cn.hasSuffix("AppDelegate") { return delegateObj }
                }
                if cls == "NSCustomObject" {
                    let cn = arc.text(o.objectRef("NSClassName")) ?? ""
                    if cn == "NSApplication" { return self }
                    if cn.hasSuffix("AppDelegate") { return delegateObj }
                }
            }
            if let m = menus[idx] { return m }
            if let it = menuItems[idx] { return it }
            if let o = arc.object(idx) {
                let cls = arc.className(o.classIndex)
                if cls == "NSMenu" { return buildMenu(idx) }
                if cls == "NSMenuItem" { return buildItem(idx) }
            }
            return nil
        }

        // NSNibControlConnector: NSSource (NSMenuItem) + NSLabel (action
        // selector, e.g. "terminate:") -> set the item's action.
        for (i, o) in arc.objects.enumerated() where arc.className(o.classIndex) == "NSNibControlConnector" {
            let label = arc.text(o.objectRef("NSLabel")) ?? ""
            guard !label.isEmpty else { continue }
            if let srcIdx = o.objectRef("NSSource"), let item = buildItem(srcIdx) {
                item.action = label
            }
        }

        for (i, o) in arc.objects.enumerated() where arc.className(o.classIndex) == "NSNibOutletConnector" {
            let label = arc.text(o.objectRef("NSLabel")) ?? ""
            guard let src = resolve(o.objectRef("NSSource")),
                  let dst = resolve(o.objectRef("NSDestination")) else { continue }
            if src === self, label == "delegate" {
                _dwAppDelegateObject = dst
                if let d = dst as? any NSApplicationDelegate { self.delegate = d }
            } else if let obj = src as? NSObject, _responds(obj, "setValue:forKey:") {
                let key = label.hasSuffix(":") ? String(label.dropLast()) : label
                obj.setValue(dst as? NSObject, forKey: key)
            }
        }

        if self.mainMenu == nil {
            self.setMainMenu(mainMenu)
        }
        return true
    }

    /// Instantiate an Objective-C / Swift class by its runtime class name.
    private func _dwInstantiateClass(_ name: String) -> AnyObject? {
        let cls = name.withCString { objc_getClass($0) }
        guard let cls else { return nil }
        guard let raw = _dwNibObjcAllocInit(UnsafeMutableRawPointer(mutating: cls)) else { return nil }
        return Unmanaged<AnyObject>.fromOpaque(UnsafeRawPointer(raw)).takeUnretainedValue()
    }
}
