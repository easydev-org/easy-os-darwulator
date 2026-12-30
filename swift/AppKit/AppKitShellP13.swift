// P1.3 input / IME / hotkeys: IME composition delivery to the first
// responder (NSTextInputClient / NSTextView) and global hot key dispatch
// (RegisterHotKey equivalent).  All additions live in this file as free
// functions / extensions so existing class vtables stay intact.

import Foundation

@_silgen_name("dw_ws_ime_text") private func _dwIMETextRaw(_ kind: Int32, _ buf: UnsafeMutablePointer<UInt8>?, _ cap: Int) -> Int32
@_silgen_name("dw_ws_ime_set_marked") func _dwIMESetMarked(_ text: UnsafePointer<CChar>?) -> Int32
@_silgen_name("dw_ws_ime_commit") func _dwIMECommit(_ text: UnsafePointer<CChar>?) -> Int32
@_silgen_name("dw_ws_ime_committed_count") func _dwIMECommittedCount() -> Int32
@_silgen_name("dw_ws_hotkey_register") private func _dwHotKeyRegisterRaw(_ keycode: Int32, _ modifiers: Int32) -> UInt32
@_silgen_name("dw_ws_hotkey_unregister") private func _dwHotKeyUnregisterRaw(_ id: UInt32) -> Int32
@_silgen_name("dw_ws_hotkey_fire") func _dwHotKeyFire(_ keycode: Int32, _ modifiers: Int32) -> UInt32
@_silgen_name("dw_ws_hotkey_count") func _dwHotKeyCount() -> Int32
@_silgen_name("dw_ws_hotkey_info") func _dwHotKeyInfo(_ i: Int32, _ out: UnsafeMutablePointer<Int64>?) -> Int32

func _dwIMEGetText(_ kind: Int32) -> String {
    var buf = [UInt8](repeating: 0, count: 512)
    let n = buf.withUnsafeMutableBufferPointer { p in _dwIMETextRaw(kind, p.baseAddress, p.count) }
    if n <= 0 { return "" }
    return String(decoding: buf[0..<min(Int(n), buf.count)], as: UTF8.self)
}

/// Log of IME deliveries (marked/commit) observed by the responder, useful
/// for probes and diagnostics.
nonisolated(unsafe) public var _dwIMEEvents: [String] = []

/// Deliver an IME composition update (kind 11) or commit (kind 12) to the key
/// window's first responder (or content view).  NSTextInputClient conformers
/// receive setMarkedText / insertText; NSTextView subclasses get the text
/// appended (marked text is tracked in `_dwMarkedText` until committed).
@discardableResult
public func _dwDeliverIME(kind: Int, text: String) -> Bool {
    _dwIMEEvents.append((kind == 11 ? "marked:" : "commit:") + text)
    let win = NSApplication.sharedApplication().keyWindow
    let resp: AnyObject? = (win?.firstResponder as AnyObject?) ?? (win?.contentView as AnyObject?)
    guard let r = resp else { return false }
    if let tv = r as? NSTextView {
        _dwTextViewIME(tv, kind: kind, text: text)
        return true
    }
    if let client = r as? NSTextInputClient {
        let sel = NSRange(location: NSMaxRange(tvRange(text: text)), length: 0)
        let rep = NSRange(location: NSNotFound, length: 0)
        if kind == 11 {
            client.setMarkedText(text, selectedRange: sel, replacementRange: rep)
        } else {
            client.insertText(text, replacementRange: rep)
        }
        return true
    }
    // Fallback: plain NSResponder: forward the characters via insertText.
    if kind == 12, _responds(r, "insertText:") {
        _ = _sendSelector(r, "insertText:", text as AnyObject)
        return true
    }
    return false
}

private func tvRange(text: String) -> NSRange { return NSRange(location: 0, length: text.count) }

func _dwTextViewIME(_ tv: NSTextView, kind: Int, text: String) {
    let key = ObjectIdentifier(tv)
    if kind == 11 {
        _dwMarkedText[key] = text
    } else {
        _dwMarkedText[key] = ""
        tv.insertText(text)
    }
}

nonisolated(unsafe) private var _dwMarkedText: [ObjectIdentifier: String] = [:]

extension NSTextView {
    /// Current IME composition (marked) text, as set by the input method.
    public var markedText: String { return _dwMarkedText[ObjectIdentifier(self)] ?? "" }
    public func setMarkedText(_ text: String) { _dwMarkedText[ObjectIdentifier(self)] = text }
    public func unmarkText() { _dwMarkedText[ObjectIdentifier(self)] = "" }
}

extension NSTextField {
    public var markedText: String { return _dwMarkedText[ObjectIdentifier(self)] ?? "" }
    public func setMarkedText(_ text: String) { _dwMarkedText[ObjectIdentifier(self)] = text }
    public func unmarkText() { _dwMarkedText[ObjectIdentifier(self)] = "" }
}

// ---- global hot keys ------------------------------------------------------

nonisolated(unsafe) private var _dwHotKeyHandlers: [UInt32: () -> Void] = [:]
nonisolated(unsafe) public var _dwHotKeyFiredLog: [UInt32] = []

/// Register a global hot key (keycode + NSEvent.ModifierFlags raw value) and a
/// handler to run when the key is pressed while the app is in the foreground
/// (or simulated via `dw_ws_hotkey_fire`).  Returns the hot key id.
@discardableResult
public func dwRegisterHotKey(keycode: Int, modifiers: NSEvent.ModifierFlags, handler: @escaping () -> Void) -> UInt32 {
    let id = _dwHotKeyRegisterRaw(Int32(keycode), Int32(bitPattern: UInt32(truncatingIfNeeded: modifiers.rawValue)))
    if id != 0 { _dwHotKeyHandlers[id] = handler }
    return id
}

@discardableResult
public func dwUnregisterHotKey(_ id: UInt32) -> Bool {
    _dwHotKeyHandlers.removeValue(forKey: id)
    return _dwHotKeyUnregisterRaw(id) == 0
}

func _dwHotKeyFired(_ id: UInt32) {
    _dwHotKeyFiredLog.append(id)
    if let h = _dwHotKeyHandlers[id] { h() }
}
