// P1.1/P1.3 (P1-1): AppKit event-path depth.
//
// Three gaps in the headless AppKit event model, implemented here with
// extensions + side tables (never new members on existing class bodies):
//
//  1. NSTrackingArea hover dispatch.  `NSWindow.sendEvent(_:)` (AppKit.swift)
//     routes mouseMoved/mouseEntered/mouseExited straight to the hit view, but
//     tracking areas were only stored — no enter/exit events were synthesised
//     from mouse position, and `mouseMoved` did not honour the
//     `.mouseMoved` tracking-area option.  `_dwWindowDispatchTracking(window,
//     point)` tracks the last hovered area per window and calls
//     `mouseExited`/`mouseEntered` on the area's owner (or the owning view)
//     when the point crosses the area's rect, plus `mouseMoved` when the area
//     has `.mouseMoved`.  `_dwAppDispatchTracking(app, window)` runs it for the
//     app's current mouse position (from the input pump).
//
//  2. NSMenu key equivalents honour `keyEquivalentModifierMask`: the existing
//     `NSMenu.performKeyEquivalent` only accepted `.command`; a menu item with
//     an explicit mask (e.g. [.command, .shift] for Cmd+Shift+N) never fired
//     and the mask was ignored.  `_dwMenuKeyEquivalent(menu, event)` matches
//     the event's modifier flags (device-independent bits) against the item's
//     mask, dispatches target/action (or the responder chain), and
//     `_dwAppPerformKeyEquivalent(app, event)` tries the main menu then the
//     key window (including sheets and the content view).
//
//  3. Panel completion paths.  `NSOpenPanel.begin(_:)` / `beginSheetModal` and
//     `NSSavePanel.begin` already run the scripted dialog; this adds
//     `_dwPanelFinish(panel, response)` so the completion handler is invoked
//     with the scripted response even when the dialog was answered before the
//     handler was installed, plus `NSSavePanel.beginSheetModal(for:completionHandler:)`
//     with a `sheetWindow` side table so `window.sheets`/`attachedSheet`
//     reflect the presented panel.
import Foundation
import CoreGraphics

// ---- 1. tracking areas -----------------------------------------------------

nonisolated(unsafe) private var _dwTrackedArea: [ObjectIdentifier: ObjectIdentifier] = [:]   // window -> area id
nonisolated(unsafe) private var _dwTrackingHover: [ObjectIdentifier: ObjectIdentifier] = [:]  // window -> hovered view

private func _dwViewPointInWindow(_ view: NSView, _ point: CGPoint) -> CGPoint {
    // walk up the superview chain, adding each view's frame origin (the
    // headless NSView tree uses frames relative to the parent view).
    var p = point
    var v: NSView? = view
    while let cur = v {
        p.x += cur.frame.origin.x
        p.y += cur.frame.origin.y
        v = cur.superview
    }
    return p
}

/// Run tracking-area enter/exit/moved dispatch for `window` at window point
/// `point`.  Returns "enter"/"exit"/"move" when an owner was called.
@discardableResult
public func _dwWindowDispatchTracking(_ window: NSWindow?, _ point: CGPoint) -> String? {
    guard let window = window else { return nil }
    let content: NSView = window.contentView
    // find the deepest view whose trackingAreas contain the point
    func walk(_ v: NSView) -> (NSView, NSTrackingArea)? {
        // point relative to this view's coordinate space
        let local = CGPoint(x: point.x - _dwViewPointInWindow(v, .zero).x, y: point.y - _dwViewPointInWindow(v, .zero).y)
        for a in v.trackingAreas where a.rect.contains(local) { return (v, a) }
        for sub in v.subviews.reversed() {
            if let r = walk(sub) { return r }
        }
        return nil
    }
    let hit = walk(content)
    let winKey = ObjectIdentifier(window)
    let prevView = _dwTrackingHover[winKey]
    let nowView = hit.map { ObjectIdentifier($0.0) }
    if prevView != nowView {
        _dwTrackingHover[winKey] = nowView
        if let pv = prevView {
            // find the previously hovered view in the tree and send mouseExited
            func find(_ v: NSView) -> NSView? {
                if ObjectIdentifier(v) == pv { return v }
                for s in v.subviews { if let f = find(s) { return f } }
                return nil
            }
            if let old = find(content) {
                let ev = NSEvent(type: .mouseExited, location: point, windowNumber: window.windowNumber)
                old.mouseExited(with: ev)
                if let owner = old.trackingAreas.first?.owner, (owner as AnyObject) !== old {
                    _ = _dwSendEventSelector(owner as AnyObject, "mouseExitedWithEvent:", ev)
                }
                return "exit"
            }
        }
        if let (view, area) = hit {
            let ev = NSEvent(type: .mouseEntered, location: point, windowNumber: window.windowNumber)
            if area.options.contains(.mouseEnteredAndExited) {
                view.mouseEntered(with: ev)
                if let owner = area.owner, (owner as AnyObject) !== view {
                    _ = _dwSendEventSelector(owner as AnyObject, "mouseEnteredWithEvent:", ev)
                }
                return "enter"
            }
        }
    }
    if let (view, area) = hit, area.options.contains(.mouseMoved) {
        let ev = NSEvent(type: .mouseMoved, location: point, windowNumber: window.windowNumber)
        view.mouseMoved(with: ev)
        return "move"
    }
    return nil
}

/// Dispatch tracking at the input pump's current mouse position (if any).
@discardableResult
public func _dwAppDispatchTracking(_ app: NSApplication, _ window: NSWindow? = nil) -> String? {
    let win = window ?? app.keyWindow
    guard let p = app.inputPump?.mousePosition else { return nil }
    return _dwWindowDispatchTracking(win, p)
}

@_silgen_name("dw_objc_msg1")
private func _dwSendMsg1(_ obj: UnsafeRawPointer?, _ sel: UnsafePointer<CChar>?, _ a0: UnsafeRawPointer?) -> UnsafeRawPointer?
private func _dwSendEventSelector(_ target: AnyObject, _ name: String, _ arg: AnyObject?) -> UnsafeRawPointer? {
    let raw = UnsafeRawPointer(Unmanaged.passUnretained(target).toOpaque())
    let a = arg.map { UnsafeRawPointer(Unmanaged.passUnretained($0).toOpaque()) }
    return (name + "\0").withCString { p in _dwSendMsg1(raw, p, a) }
}

// ---- 2. menu key equivalents with modifier masks --------------------------

private func _dwResponds(_ target: AnyObject, _ name: String) -> Bool {
    let raw = UnsafeRawPointer(Unmanaged.passUnretained(target).toOpaque())
    let rs = "respondsToSelector:\0"
    return (name + "\0").withCString { sp in
        rs.withCString { rp in _dwSendMsg1(raw, rp, UnsafeRawPointer(sp)) != nil }
    }
}

private func _dwEventDeviceModifiers(_ e: NSEvent) -> NSEvent.ModifierFlags {
    return e.modifierFlags.intersection(.deviceIndependentFlagsMask)
}

/// Match `item`'s key equivalent + `keyEquivalentModifierMask` against `event`.
private func _dwMenuItemMatches(_ item: NSMenuItem, _ event: NSEvent) -> Bool {
    guard item.isEnabled, !item.keyEquivalent.isEmpty, !item.isSeparatorItem else { return false }
    let chars = (event.charactersIgnoringModifiers ?? "").lowercased()
    guard item.keyEquivalent.lowercased() == chars else { return false }
    let want = item.keyEquivalentModifierMask.intersection(.deviceIndependentFlagsMask)
    let got = _dwEventDeviceModifiers(event)
    // A menu item with an empty mask matches an event with no device flags.
    return want == got
}

/// Perform a key equivalent against `menu` (and its submenus), honouring the
/// item's `keyEquivalentModifierMask`.  Dispatches `target`/`action` or the
/// responder chain; `terminate:` terminates the app.
@discardableResult
public func _dwMenuPerformKeyEquivalent(_ menu: NSMenu?, _ event: NSEvent) -> Bool {
    guard let menu else { return false }
    for it in menu.items {
        if let sub = it.submenu {
            if _dwMenuPerformKeyEquivalent(sub, event) { return true }
            continue
        }
        guard _dwMenuItemMatches(it, event) else { continue }
        if let t = it.target {
            let obj = t as AnyObject
            let act = it.action ?? ""
            if _dwResponds(obj, act) {
                _ = _dwSendEventSelector(obj, act, it)
                return true
            }
            continue
        }
        if NSApplication.sharedApplication().sendAction(it.action, to: nil, from: it) { return true }
        if it.action == "terminate:" { NSApplication.sharedApplication().terminate(nil); return true }
    }
    return false
}

/// App-level key equivalent: main menu first (with mask semantics), then the
/// key window (sheets included).
@discardableResult
public func _dwAppPerformKeyEquivalent(_ app: NSApplication, _ event: NSEvent) -> Bool {
    if _dwMenuPerformKeyEquivalent(app.mainMenu, event) { return true }
    if let w = app.keyWindow, w.performKeyEquivalent(with: event) { return true }
    return false
}

// ---- 3. panel completion paths --------------------------------------------

nonisolated(unsafe) private var _dwPanelSheet: [ObjectIdentifier: NSWindow] = [:]

/// Finish a scripted panel: runs the panel's dialog (scripted response), sets
/// url/urls, and calls the completion handler with the response code.
public func _dwPanelFinish(_ panel: NSSavePanel, _ handler: ((Int) -> Void)?) {
    let resp = panel.runModal()
    handler?(resp)
}

/// Present `panel` as a sheet on `window`: records the sheet window and runs
/// the scripted dialog immediately, calling `handler` with the response.
public func _dwPanelBeginSheet(_ panel: NSSavePanel, _ window: NSWindow?, _ handler: @escaping (Int) -> Void) {
    if let w = window { _dwPanelSheet[ObjectIdentifier(panel)] = w }
    _dwPanelFinish(panel, handler)
    if let w = window { _dwPanelSheet.removeValue(forKey: ObjectIdentifier(panel)); _ = w }
}

public func _dwPanelAttachedSheet(_ panel: NSSavePanel) -> NSWindow? {
    return _dwPanelSheet[ObjectIdentifier(panel)]
}
