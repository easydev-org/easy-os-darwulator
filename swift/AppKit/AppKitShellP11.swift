// P1.1 shell/dialog/tray bridge: NSSavePanel/NSOpenPanel dialogs and
// NSStatusItem tray entries are backed by the window server tables in
// crates/libsystem/src/winsrv.rs (dw_ws_dialog_* / dw_ws_status_*).  A test
// harness (or the shell) drives the dialog with dw_ws_dialog_script /
// dw_ws_dialog_pick / dw_ws_dialog_cancel; runModal() blocks until answered.

@_silgen_name("_dw_sleep_ns") private func _dwShellSleepNs(_ ns: UInt64)
@_silgen_name("dw_ws_dialog_create") func _wsDialogCreate(_ kind: Int32, _ title: UnsafePointer<CChar>?, _ dir: UnsafePointer<CChar>?, _ name: UnsafePointer<CChar>?, _ multi: Int32, _ allowsDirs: Int32, _ allowsFiles: Int32) -> UInt32
@_silgen_name("dw_ws_dialog_update") func _wsDialogUpdate(_ id: UInt32, _ title: UnsafePointer<CChar>?, _ dir: UnsafePointer<CChar>?, _ name: UnsafePointer<CChar>?) -> Int32
@_silgen_name("dw_ws_dialog_count") func _wsDialogCount() -> Int32
@_silgen_name("dw_ws_dialog_pending") func _wsDialogPending() -> UInt32
@_silgen_name("dw_ws_dialog_pick") func _wsDialogPick(_ id: UInt32, _ path: UnsafePointer<CChar>?) -> Int32
@_silgen_name("dw_ws_dialog_cancel") func _wsDialogCancel(_ id: UInt32) -> Int32
@_silgen_name("dw_ws_dialog_result") func _wsDialogResult(_ kind: Int32, _ outPaths: UnsafeMutablePointer<UInt8>?, _ cap: Int, _ outCount: UnsafeMutablePointer<Int32>?) -> Int32
@_silgen_name("dw_ws_dialog_script") func _wsDialogScript(_ kind: Int32, _ action: Int32, _ path: UnsafePointer<CChar>?) -> Int32
@_silgen_name("dw_ws_status_register") func _wsStatusRegister(_ title: UnsafePointer<CChar>?, _ length: Int32, _ visible: Int32) -> UInt32
@_silgen_name("dw_ws_status_update") func _wsStatusUpdate(_ id: UInt32, _ title: UnsafePointer<CChar>?, _ length: Int32, _ visible: Int32) -> Int32
@_silgen_name("dw_ws_status_remove") func _wsStatusRemove(_ id: UInt32) -> Int32
@_silgen_name("dw_ws_status_count") func _wsStatusCount() -> Int32
@_silgen_name("dw_ws_status_text") func _wsStatusText(_ id: UInt32, _ buf: UnsafeMutablePointer<UInt8>?, _ cap: Int) -> Int32
@_silgen_name("dw_ws_status_clear_menu") func _wsStatusClearMenu(_ id: UInt32) -> Int32
@_silgen_name("dw_ws_status_add_menu") func _wsStatusAddMenu(_ id: UInt32, _ title: UnsafePointer<CChar>?, _ action: UnsafePointer<CChar>?, _ key: UnsafePointer<CChar>?, _ flags: Int32) -> Int32
@_silgen_name("dw_ws_status_click") func _wsStatusClick(_ id: UInt32) -> Int32
@_silgen_name("dw_ws_status_menu_open") func _wsStatusMenuOpen(_ id: UInt32) -> Int32
@_silgen_name("dw_ws_status_menu_select") func _wsStatusMenuSelect(_ id: UInt32, _ idx: Int32) -> Int32
@_silgen_name("dw_ws_status_rect") func _wsStatusRect(_ screenW: Int32, _ id: UInt32, _ out: UnsafeMutablePointer<Int64>?) -> Int32
@_silgen_name("dw_ws_status_hit") func _wsStatusHit(_ screenW: Int32, _ x: Int32) -> UInt32

/// Publish the panel to the window server and block in runModal() until a
/// scripted (or harness-driven) response arrives.  Returns (response, paths).
func _dwRunPanelDialog(_ panel: NSSavePanel, kind: Int32) -> (Int, [String]) {
    let open = panel as? NSOpenPanel
    let multi: Int32 = (open?.allowsMultipleSelection ?? false) ? 1 : 0
    let allowsDirs: Int32 = (kind == 0) ? ((open?.canChooseDirectories ?? false) ? 1 : 0) : 0
    let allowsFiles: Int32 = (kind == 0) ? ((open?.canChooseFiles ?? true) ? 1 : 0) : 1
    let dirPath = panel.directoryURL?.path ?? ""
    var id: UInt32 = 0
    panel.title.withCString { t in
        dirPath.withCString { d in
            panel.nameFieldStringValue.withCString { n in
                id = _wsDialogCreate(kind, t, d, n, multi, allowsDirs, allowsFiles)
            }
        }
    }
    if id == 0 { return (1, []) }
    // A scripted response is applied inside dw_ws_dialog_create (active=false);
    // otherwise wait for the harness to pick/cancel.
    var iters = 0
    while _wsDialogPending() != 0 && iters < 2000 {
        _dwShellSleepNs(1_000_000) // 1 ms
        iters += 1
    }
    if _wsDialogPending() != 0 {
        // No responder: fall back to the default accept so we never hang.
        // For an open panel with no selection, accept the current name field.
        var fallback = panel.nameFieldStringValue
        if !dirPath.isEmpty && !fallback.isEmpty && !fallback.hasPrefix("/") {
            fallback = dirPath.hasSuffix("/") ? dirPath + fallback : dirPath + "/" + fallback
        }
        fallback.withCString { _ = _wsDialogPick(id, $0) }
    }
    var buf = [UInt8](repeating: 0, count: 4096)
    var count: Int32 = 0
    let resp = Int(_wsDialogResult(kind, &buf, buf.count, &count))
    var paths: [String] = []
    if resp == 1 && count > 0 {
        let s = String(decoding: buf.prefix(while: { $0 != 0 }), as: UTF8.self)
        paths = s.split(separator: "\n", omittingEmptySubsequences: true).map(String.init)
    }
    return (resp, paths)
}

// ---- NSStatusItem <-> winsrv status item (tray) ----

nonisolated(unsafe) private var _dwStatusIDs: [UInt: UInt32] = [:]

private func _dwStatusKey(_ item: NSStatusItem) -> UInt {
    UInt(bitPattern: UnsafeRawPointer(Unmanaged.passUnretained(item).toOpaque()))
}

public func _dwStatusItemID(_ item: NSStatusItem) -> UInt32 {
    return _dwStatusIDs[_dwStatusKey(item)] ?? 0
}

func _dwStatusItemRegister(_ item: NSStatusItem) {
    let title = item.button?.title ?? ""
    var id: UInt32 = 0
    title.withCString { t in
        id = _wsStatusRegister(t, Int32(item.length), item.visible ? 1 : 0)
    }
    _dwStatusIDs[_dwStatusKey(item)] = id
    _dwStatusItemSync(item)
}

public func _dwStatusItemSync(_ item: NSStatusItem) {
    let id = _dwStatusItemID(item)
    if id == 0 { return }
    let title = item.button?.title ?? ""
    title.withCString { t in
        _ = _wsStatusUpdate(id, t, Int32(item.length), item.visible ? 1 : 0)
    }
    // Mirror the item's menu into the tray menu table.
    _ = _wsStatusClearMenu(id)
    if let menu = item.menu {
        func add(_ it: NSMenuItem) {
            if it.isSeparatorItem {
                _ = _wsStatusAddMenu(id, nil, nil, nil, 1)
                return
            }
            let flags: Int32 = (it.isEnabled ? 0 : 2) | (it.state != 0 ? 4 : 0)
            it.title.withCString { t in
                (it.action ?? "").withCString { a in
                    it.keyEquivalent.withCString { k in
                        _ = _wsStatusAddMenu(id, t, a, k, flags)
                    }
                }
            }
            if let sub = it.submenu {
                for s in sub.items { add(s) }
            }
        }
        for it in menu.items { add(it) }
    }
}

/// A status bar button's title changed: re-sync the owning status item's
/// tray entry so the window server sees the new title.  Called from the
/// @objc(setTitle:) implementation on NSStatusBarButton (no stored-property
/// observer on NSButton, which would change the class ABI).
func _dwButtonTitleChanged(_ button: NSButton) {
    for it in NSStatusBar.system().items {
        if let b = it.button, (b as AnyObject) === (button as AnyObject) {
            _dwStatusItemSync(it)
        }
    }
}

extension NSStatusBarButton {
    @objc(setTitle:) public func setTitleShell(_ t: String?) {
        self.title = t ?? ""
        _dwButtonTitleChanged(self)
    }
    @objc(title) public func titleShell() -> String { return title }
}

/// Simulate a tray click on the status item: opens its menu (when set) or
/// invokes target/action.  Returns 1 when the tray item was found.
@discardableResult
public func _dwStatusItemClick(_ item: NSStatusItem) -> Int32 {
    let id = _dwStatusItemID(item)
    if id == 0 { return 0 }
    let ok = _wsStatusClick(id)
    if item.menu == nil, let t = item.target, let a = item.action {
        _ = _dwShellSendSelector(t, a, item.button)
    }
    return ok
}

@_silgen_name("dw_objc_msg1")
private func _dwShellMsg1(_ obj: UnsafeRawPointer?, _ sel: UnsafePointer<CChar>?, _ a0: UnsafeRawPointer?) -> UnsafeRawPointer?

private func _dwShellSendSelector(_ target: AnyObject, _ name: String, _ arg: AnyObject?) -> UnsafeRawPointer? {
    let raw = UnsafeRawPointer(Unmanaged.passUnretained(target).toOpaque())
    let a = arg.map { UnsafeRawPointer(Unmanaged.passUnretained($0).toOpaque()) }
    let sel = name + "\0"
    return sel.withCString { p in _dwShellMsg1(raw, p, a) }
}

/// Select tray menu item `index` of the status item (scripted menu tracking):
/// returns 1 when the item is enabled and its action was dispatched.
@discardableResult
public func _dwStatusItemSelectMenu(_ item: NSStatusItem, _ index: Int) -> Int32 {
    let id = _dwStatusItemID(item)
    if id == 0 { return 0 }
    let ok = _wsStatusMenuSelect(id, Int32(index))
    if ok == 1, let menu = item.menu, index >= 0, index < menu.items.count {
        let it = menu.items[index]
        if let t = it.target {
            _ = _dwShellSendSelector(t, it.action ?? "", it)
        } else {
            _ = NSApplication.sharedApplication().sendAction(it.action, to: nil, from: it)
        }
    }
    return ok
}

// ---- ObjC selectors for NSSavePanel / NSOpenPanel / NSStatusItem ----

extension NSSavePanel {
    @objc(savePanel) public class func savePanelObjc() -> NSSavePanel { return savePanel() }
    @objc(setTitle:) public func setTitleObjc(_ t: String) { setTitle(t) }
    @objc(setNameFieldStringValue:) public func setNameFieldStringValueObjc(_ s: String) { setNameFieldStringValue(s) }
    @objc(setDirectoryURL:) public func setDirectoryURLObjc(_ u: NSURL?) {
        if let p = u?.path { setDirectoryURL(URL(fileURLWithPath: p)) } else { setDirectoryURL(nil) }
    }
    @objc(setAllowedFileTypes:) public func setAllowedFileTypesObjc(_ t: [String]?) { setAllowedFileTypes(t) }
    @objc(setCanCreateDirectories:) public func setCanCreateDirectoriesObjc(_ b: Bool) { setCanCreateDirectories(b) }
    @objc(setShowsHiddenFiles:) public func setShowsHiddenFilesObjc(_ b: Bool) { setShowsHiddenFiles(b) }
    @objc(beginWithCompletionHandler:) public func beginObjc(_ handler: @escaping (Int) -> Void) { begin(handler) }
    @objc(beginSheetModalForWindow:completionHandler:) public func beginSheetModalObjc(_ window: NSWindow?, _ handler: @escaping (Int) -> Void) {
        beginSheetModal(for: window, completionHandler: handler)
    }
    @objc(cancel:) public func cancelObjc(_ sender: AnyObject?) { cancel(sender) }
    @objc(ok:) public func okObjc(_ sender: AnyObject?) { ok(sender) }
}

extension NSOpenPanel {
    @objc(openPanel) public class func openPanelObjc() -> NSOpenPanel { return openPanel() }
    @objc(setAllowsMultipleSelection:) public func setAllowsMultipleSelectionObjc(_ b: Bool) { allowsMultipleSelection = b }
    @objc(setCanChooseDirectories:) public func setCanChooseDirectoriesObjc(_ b: Bool) { canChooseDirectories = b }
    @objc(setCanChooseFiles:) public func setCanChooseFilesObjc(_ b: Bool) { canChooseFiles = b }
    @objc(setResolvesAliases:) public func setResolvesAliasesObjc(_ b: Bool) { resolvesAliases = b }
}

// P1.1: `.webloc` helper in an extension (adding members to the NSWorkspace
// class body would shift its vtable and break prebuilt clients like p21).
extension NSWorkspace {
    /// Read a `.webloc` property list (XML `<key>URL</key><string>…</string>`)
    /// and return the URL it names.
    public func _dwReadWebloc(_ url: URL) -> URL? {
        guard let nsd = NSData(contentsOfFile: url.path) else { return nil }
        let parsed = NSPropertyListSerialization.propertyList(with: nsd, options: 0, format: nil, error: nil)
        if let d = parsed as? NSDictionary, let u = d.objectForKey(NSString(utf8String: "URL")) as? NSString, let s = u.utf8String {
            let str = String(cString: s)
            if let out = URL(string: str) { return out }
            return URL(fileURLWithPath: str)
        }
        let rawStr: String? = nsd.bytes().map { p in
            let n = nsd.length
            let buf = UnsafeBufferPointer(start: p, count: n)
            return String(decoding: buf, as: UTF8.self)
        }
        if let raw = rawStr, let lt = raw.range(of: "<string>") {
            let rest = String(raw[lt.upperBound...])
            if let gt = rest.range(of: "</string>") {
                let s = String(rest[..<gt.lowerBound]).trimmingCharacters(in: .whitespacesAndNewlines)
                if let out = URL(string: s) { return out }
            }
        }
        return nil
    }
}

// ---- P1.2 DPI / multi-monitor helpers -------------------------------------
//
// NSWindow.screen is implemented in AppKitSurfaceP28; backing conversion and
// screen coordinate helpers live here in extensions so existing class vtables
// stay intact.

extension NSWindow {
    /// Convert a rect in window point coordinates to backing (device) pixels.
    public func _dwToBacking(_ r: CGRect) -> CGRect {
        let s = backingScaleFactor
        return CGRect(x: r.origin.x * s, y: r.origin.y * s, width: r.size.width * s, height: r.size.height * s)
    }
    public func _dwFromBacking(_ r: CGRect) -> CGRect {
        let s = backingScaleFactor
        return CGRect(x: r.origin.x / s, y: r.origin.y / s, width: r.size.width / s, height: r.size.height / s)
    }
    /// Screen coordinate conversion (window frames are in screen points, with
    /// the primary display at (0,0); the same origin as NSScreen.frame).
    public func _dwToScreen(_ r: CGRect) -> CGRect {
        return CGRect(x: frame.origin.x + r.origin.x, y: frame.origin.y + r.origin.y, width: r.size.width, height: r.size.height)
    }
    public func _dwFromScreen(_ r: CGRect) -> CGRect {
        return CGRect(x: r.origin.x - frame.origin.x, y: r.origin.y - frame.origin.y, width: r.size.width, height: r.size.height)
    }
}

extension NSView {
    /// View-local points -> backing pixels using the view's window scale.
    public func _dwToBacking(_ r: CGRect) -> CGRect {
        let s = window?.backingScaleFactor ?? 1.0
        return CGRect(x: r.origin.x * s, y: r.origin.y * s, width: r.size.width * s, height: r.size.height * s)
    }
    public func _dwFromBacking(_ r: CGRect) -> CGRect {
        let s = window?.backingScaleFactor ?? 1.0
        return CGRect(x: r.origin.x / s, y: r.origin.y / s, width: r.size.width / s, height: r.size.height / s)
    }
}

extension NSScreen {
    /// Largest pixel count of the screen: points * scale.
    public var _dwPixelSize: CGSize {
        return CGSize(width: frame.width * backingScaleFactor, height: frame.height * backingScaleFactor)
    }
}
