@_exported import Foundation
@_exported import CoreGraphics
@_exported import QuartzCore

// =====================================================================
// P21 — Window server bridge + desktop integration for AppKit/Foundation:
// NSWorkspace / NSRunningApplication, NSScreen displays, NSCursor, menu bar
// + Dock, clipboard sync, drag-and-drop session, app bundles (*.app) and
// window-server synchronization for NSWindow/NSApplication.
// =====================================================================

// ---- C ABI to crates/libsystem/src/winsrv.rs -----------------------------

@_silgen_name("dw_ws_reset") func _wsReset()
@_silgen_name("dw_ws_display_add") func _wsDisplayAdd(_ w: Int32, _ h: Int32, _ s: Double, _ name: UnsafePointer<CChar>?) -> Int32
@_silgen_name("dw_ws_display_count") func _wsDisplayCount() -> Int32
@_silgen_name("dw_ws_display_info") func _wsDisplayInfo(_ i: Int32, _ out: UnsafeMutablePointer<Int64>?) -> Int32
@_silgen_name("dw_ws_display_bounds") func _wsDisplayBounds(_ i: Int32, _ out: UnsafeMutablePointer<Int64>?) -> Int32
@_silgen_name("dw_ws_register_app") func _wsRegisterApp(_ pid: Int32, _ name: UnsafePointer<CChar>?, _ bid: UnsafePointer<CChar>?) -> Int32
@_silgen_name("dw_ws_app_count") func _wsAppCount() -> Int32
@_silgen_name("dw_ws_app_info") func _wsAppInfo(_ i: Int32, _ out: UnsafeMutablePointer<Int64>?) -> Int32
@_silgen_name("dw_ws_app_text") func _wsAppText(_ i: Int32, _ which: Int32, _ buf: UnsafeMutablePointer<UInt8>?, _ cap: Int) -> Int32
@_silgen_name("dw_ws_app_activate") func _wsAppActivate(_ pid: Int32) -> Int32
@_silgen_name("dw_ws_app_hide") func _wsAppHide(_ pid: Int32, _ hidden: Int32) -> Int32
@_silgen_name("dw_ws_app_terminate") func _wsAppTerminate(_ pid: Int32) -> Int32
@_silgen_name("dw_ws_active_pid") func _wsActivePid() -> Int32
@_silgen_name("dw_ws_window_create") func _wsWindowCreate(_ pid: Int32, _ title: UnsafePointer<CChar>?, _ x: Int32, _ y: Int32, _ w: Int32, _ h: Int32, _ style: Int32) -> UInt64
@_silgen_name("dw_ws_window_update") func _wsWindowUpdate(_ id: UInt64, _ title: UnsafePointer<CChar>?, _ x: Int32, _ y: Int32, _ w: Int32, _ h: Int32, _ level: Int32) -> Int32
@_silgen_name("dw_ws_window_set_visible") func _wsWindowSetVisible(_ id: UInt64, _ v: Int32) -> Int32
@_silgen_name("dw_ws_window_focus") func _wsWindowFocus(_ id: UInt64) -> Int32
@_silgen_name("dw_ws_window_set_key") func _wsWindowSetKey(_ id: UInt64, _ v: Int32) -> Int32
@_silgen_name("dw_ws_window_set_main") func _wsWindowSetMain(_ id: UInt64, _ v: Int32) -> Int32
@_silgen_name("dw_ws_window_minimize") func _wsWindowMinimize(_ id: UInt64, _ v: Int32) -> Int32
@_silgen_name("dw_ws_window_zoom") func _wsWindowZoom(_ id: UInt64, _ v: Int32) -> Int32
@_silgen_name("dw_ws_window_fullscreen") func _wsWindowFullscreen(_ id: UInt64, _ v: Int32) -> Int32
@_silgen_name("dw_ws_window_close") func _wsWindowClose(_ id: UInt64) -> Int32
@_silgen_name("dw_ws_window_set_pixels") func _wsWindowSetPixels(_ id: UInt64, _ w: Int32, _ h: Int32, _ rgba: UnsafePointer<UInt8>?, _ len: Int) -> Int32
@_silgen_name("dw_ws_window_count") func _wsWindowCount() -> Int32
@_silgen_name("dw_ws_window_info") func _wsWindowInfo(_ i: Int32, _ out: UnsafeMutablePointer<Int64>?) -> Int32
@_silgen_name("dw_ws_window_title") func _wsWindowTitle(_ i: Int32, _ buf: UnsafeMutablePointer<UInt8>?, _ cap: Int) -> Int32
@_silgen_name("dw_ws_window_set_accept_drop") func _wsWindowSetAcceptDrop(_ id: UInt64, _ v: Int32) -> Int32
@_silgen_name("dw_ws_window_at") func _wsWindowAt(_ x: Int32, _ y: Int32) -> UInt64
@_silgen_name("dw_ws_dock_hit") func _wsDockHit(_ x: Int32, _ y: Int32, _ sw: Int32, _ sh: Int32) -> Int32
@_silgen_name("dw_ws_menu_clear") func _wsMenuClear(_ appName: UnsafePointer<CChar>?)
@_silgen_name("dw_ws_menu_add") func _wsMenuAdd(_ title: UnsafePointer<CChar>?, _ action: UnsafePointer<CChar>?, _ key: UnsafePointer<CChar>?, _ flags: Int32) -> Int32
@_silgen_name("dw_ws_menu_count") func _wsMenuCount() -> Int32
@_silgen_name("dw_ws_menu_item_flags") func _wsMenuItemFlags(_ i: Int32) -> Int32
@_silgen_name("dw_ws_menu_item_text") func _wsMenuItemText(_ i: Int32, _ which: Int32, _ buf: UnsafeMutablePointer<UInt8>?, _ cap: Int) -> Int32
@_silgen_name("dw_ws_menu_app_name") func _wsMenuAppName(_ buf: UnsafeMutablePointer<UInt8>?, _ cap: Int) -> Int32
@_silgen_name("dw_ws_menu_select") func _wsMenuSelect(_ i: Int32) -> Int32
@_silgen_name("dw_ws_clipboard_clear") func _wsClipboardClear() -> Int32
@_silgen_name("dw_ws_clipboard_set") func _wsClipboardSet(_ kind: UnsafePointer<CChar>?, _ data: UnsafePointer<UInt8>?, _ len: Int) -> Int32
@_silgen_name("dw_ws_clipboard_get") func _wsClipboardGet(_ kind: UnsafePointer<CChar>?, _ buf: UnsafeMutablePointer<UInt8>?, _ cap: Int) -> Int32
@_silgen_name("dw_ws_clipboard_has") func _wsClipboardHas(_ kind: UnsafePointer<CChar>?) -> Int32
@_silgen_name("dw_ws_clipboard_types") func _wsClipboardTypes() -> Int32
@_silgen_name("dw_ws_clipboard_type_at") func _wsClipboardTypeAt(_ i: Int32, _ buf: UnsafeMutablePointer<UInt8>?, _ cap: Int) -> Int32
@_silgen_name("dw_ws_clipboard_change_count") func _wsClipboardChangeCount() -> Int32
@_silgen_name("dw_ws_cursor_set") func _wsCursorSet(_ x: Int32, _ y: Int32) -> Int32
@_silgen_name("dw_ws_cursor_get") func _wsCursorGet(_ out: UnsafeMutablePointer<Int32>?) -> Int32
@_silgen_name("dw_ws_cursor_kind") func _wsCursorKind(_ kind: Int32) -> Int32
@_silgen_name("dw_ws_drag_begin") func _wsDragBegin(_ kind: UnsafePointer<CChar>?, _ data: UnsafePointer<UInt8>?, _ len: Int) -> Int32
@_silgen_name("dw_ws_drag_drop") func _wsDragDrop(_ x: Int32, _ y: Int32) -> UInt64
@_silgen_name("dw_ws_drag_kind") func _wsDragKind(_ buf: UnsafeMutablePointer<UInt8>?, _ cap: Int) -> Int32
@_silgen_name("dw_ws_drag_data") func _wsDragData(_ buf: UnsafeMutablePointer<UInt8>?, _ cap: Int) -> Int32
@_silgen_name("dw_ws_drag_target") func _wsDragTarget() -> UInt64
@_silgen_name("dw_ws_input") func _wsInput(_ kind: Int32, _ gx: Double, _ gy: Double, _ code: Int32, _ flags: Int32, _ ch: UInt32) -> Int64
@_silgen_name("dw_ws_event_count") func _wsEventCount() -> Int32
@_silgen_name("dw_ws_event_pop") func _wsEventPop(_ out: UnsafeMutablePointer<Int64>?) -> Int32
@_silgen_name("dw_ws_composite") func _wsComposite(_ out: UnsafeMutablePointer<UInt8>?, _ outLen: Int, _ w: Int32, _ h: Int32) -> Int32
@_silgen_name("dw_ws_scene_pixel") func _wsScenePixel(_ w: Int32, _ h: Int32, _ x: Int32, _ y: Int32, _ out: UnsafeMutablePointer<UInt8>?) -> Int32
@_silgen_name("dw_ws_menu_bar_height") func _wsMenuBarHeight() -> Int32
@_silgen_name("dw_ws_title_bar_height") func _wsTitleBarHeight() -> Int32
@_silgen_name("dw_ws_dock_height") func _wsDockHeight() -> Int32
@_silgen_name("getpid") func _wsGetpid() -> Int32

func _wsCStr(_ s: String) -> [CChar] {
    return Array(s.utf8CString)
}

func _wsReadString(_ body: (UnsafeMutablePointer<UInt8>, Int) -> Int32) -> String {
    var buf = [UInt8](repeating: 0, count: 1024)
    let n = buf.withUnsafeMutableBufferPointer { p in body(p.baseAddress!, p.count) }
    if n <= 0 { return "" }
    return String(decoding: buf[0..<min(Int(n), buf.count)], as: UTF8.self)
}

// ---- NSScreen / displays ------------------------------------------------

@objc(NSScreen)
open class NSScreen: NSObject {
    public var displayIndex: Int
    public var frame: CGRect
    public var visibleFrame: CGRect
    public var backingScaleFactor: CGFloat
    public var localizedName: String
    public var deviceDescription: [String: Any]

    public init(index: Int, frame: CGRect, scale: CGFloat, name: String) {
        self.displayIndex = index
        self.frame = frame
        self.visibleFrame = CGRect(x: frame.minX, y: frame.minY, width: frame.width, height: frame.height - CGFloat(_wsMenuBarHeight()) - CGFloat(_wsDockHeight()))
        self.backingScaleFactor = scale
        self.localizedName = name
        self.deviceDescription = ["NSScreenNumber": NSNumber(int64: Int64(index))]
        super.init()
    }

    public static var screens: [NSScreen] {
        let n = Int(_wsDisplayCount())
        var out: [NSScreen] = []
        for i in 0..<max(1, n) {
            var info = [Int64](repeating: 0, count: 4)
            if _wsDisplayInfo(Int32(i), &info) == 0 {
                let w = CGFloat(info[0]), h = CGFloat(info[1])
                let scale = CGFloat(Double(bitPattern: UInt64(bitPattern: info[2])))
                let name = _wsReadString { p, c in _wsDisplayInfoText(Int32(i), p, c) }
                // Multi-monitor: NS coordinates have the origin at the top-left
                // of the primary screen and y grows downward for screens, so
                // the winsrv (top-left) origin maps directly.
                var b = [Int64](repeating: 0, count: 4)
                var f = CGRect(x: 0, y: 0, width: w, height: h)
                if _wsDisplayBounds(Int32(i), &b) == 0 {
                    f = CGRect(x: CGFloat(b[0]), y: CGFloat(b[1]), width: CGFloat(b[2]), height: CGFloat(b[3]))
                }
                out.append(NSScreen(index: i, frame: f, scale: scale == 0 ? 1 : scale, name: name.isEmpty ? "Display \(i)" : name))
            }
        }
        if out.isEmpty {
            out.append(NSScreen(index: 0, frame: CGRect(x: 0, y: 0, width: 1024, height: 768), scale: 1, name: "Built-in Display"))
        }
        return out
    }
    public static var mainScreen: NSScreen { return screens[0] }
    public class func screensValue() -> [NSScreen] { return screens }
    public var visibleFrameValue: CGRect { return visibleFrame }
}

@_silgen_name("dw_ws_display_text") func _wsDisplayText(_ i: Int32, _ buf: UnsafeMutablePointer<UInt8>?, _ cap: Int) -> Int32
private func _wsDisplayInfoText(_ i: Int32, _ p: UnsafeMutablePointer<UInt8>, _ c: Int) -> Int32 { return _wsDisplayText(i, p, c) }

// ---- NSCursor ------------------------------------------------------------

@objc(NSCursor)
open class NSCursor: NSObject {
    public enum Kind: Int32 {
        case arrow = 0, iBeam = 1, pointingHand = 2, crosshair = 3, openHand = 4, closedHand = 5
        case resizeLeftRight = 6, resizeUpDown = 7, disappearingItem = 8, operationNotAllowed = 9
    }
    public let kind: Kind
    public let hotSpot: CGPoint
    private static var _stack: [NSCursor] = []
    private static var _current: NSCursor = NSCursor(kind: .arrow)

    public init(kind: Kind, hotSpot: CGPoint = .zero) {
        self.kind = kind
        self.hotSpot = hotSpot
        super.init()
    }
    public static var arrow: NSCursor { return NSCursor(kind: .arrow) }
    public static var iBeam: NSCursor { return NSCursor(kind: .iBeam) }
    public static var pointingHand: NSCursor { return NSCursor(kind: .pointingHand) }
    public static var crosshair: NSCursor { return NSCursor(kind: .crosshair) }
    public static var openHand: NSCursor { return NSCursor(kind: .openHand) }
    public static var closedHand: NSCursor { return NSCursor(kind: .closedHand) }
    public static var resizeLeftRight: NSCursor { return NSCursor(kind: .resizeLeftRight) }
    public static var resizeUpDown: NSCursor { return NSCursor(kind: .resizeUpDown) }
    public static var disappearingItemCursor: NSCursor { return NSCursor(kind: .disappearingItem) }
    public static var operationNotAllowedCursor: NSCursor { return NSCursor(kind: .operationNotAllowed) }
    public static var currentSystemCursor: NSCursor? { return _current }
    public func set() {
        NSCursor._current = self
        _ = _wsCursorKind(kind.rawValue)
    }
    public class func hide() {}
    public class func unhide() {}
    public class func setHiddenUntilMouseMoves(_ flag: Bool) {}
    public func push() {
        NSCursor._stack.append(NSCursor._current)
        set()
    }
    public func pop() {
        if let prev = NSCursor._stack.popLast() { prev.set() }
    }
    public class func current() -> NSCursor { return _current }
}

// ---- NSRunningApplication / NSWorkspace ---------------------------------

@objc(NSRunningApplication)
open class NSRunningApplication: NSObject {
    public var pid: Int32
    public var name: String
    public var bundleID: String
    public var active: Bool
    public var hidden: Bool
    public var finishedLaunching: Bool = true
    public var terminated: Bool = false
    public init(pid: Int32, name: String, bundleID: String, active: Bool, hidden: Bool) {
        self.pid = pid; self.name = name; self.bundleID = bundleID; self.active = active; self.hidden = hidden
        super.init()
    }
    public var processIdentifier: Int32 { return pid }
    public var localizedName: String? { return name }
    public var bundleIdentifier: String? { return bundleID.isEmpty ? nil : bundleID }
    public var isActive: Bool { return active }
    public var isHidden: Bool { return hidden }
    public var isFinishedLaunching: Bool { return finishedLaunching }
    public var isTerminated: Bool { return terminated }
    public var activationPolicy: Int { return 0 }
    public var executableURL: URL? { return nil }
    public var bundleURL: URL? { return nil }
    @discardableResult public func activate(options: Int = 0) -> Bool {
        let r = _wsAppActivate(pid) == 0
        if r { refresh() }
        return r
    }
    @discardableResult public func hide() -> Bool {
        let r = _wsAppHide(pid, 1) == 0
        if r { refresh() }
        return r
    }
    @discardableResult public func unhide() -> Bool {
        let r = _wsAppHide(pid, 0) == 0
        if r { refresh() }
        return r
    }
    @discardableResult public func terminate() -> Bool {
        let r = _wsAppTerminate(pid) == 0
        if r { terminated = true }
        return r
    }
    @discardableResult public func forceTerminate() -> Bool { return terminate() }
    private func refresh() {
        let n = Int(_wsAppCount())
        for i in 0..<n {
            var info = [Int64](repeating: 0, count: 5)
            if _wsAppInfo(Int32(i), &info) == 0 && Int32(info[0]) == pid {
                active = info[1] != 0
                hidden = info[2] != 0
                return
            }
        }
    }
    public class func runningApplications(withBundleIdentifier bundleIdentifier: String) -> [NSRunningApplication] {
        return NSWorkspace.sharedWorkspace().runningApplications.filter { $0.bundleID == bundleIdentifier }
    }
}

public let NSWorkspaceWillLaunchApplicationNotification = "NSWorkspaceWillLaunchApplicationNotification"
public let NSWorkspaceDidLaunchApplicationNotification = "NSWorkspaceDidLaunchApplicationNotification"
public let NSWorkspaceDidTerminateApplicationNotification = "NSWorkspaceDidTerminateApplicationNotification"
public let NSWorkspaceDidActivateApplicationNotification = "NSWorkspaceDidActivateApplicationNotification"
public let NSWorkspaceDidHideApplicationNotification = "NSWorkspaceDidHideApplicationNotification"
public let NSWorkspaceDidUnhideApplicationNotification = "NSWorkspaceDidUnhideApplicationNotification"
public let NSWorkspaceScreensDidChangeNotification = "NSWorkspaceScreensDidChangeNotification"

open class NSWorkspaceOpenConfiguration: NSObject {
    public var activates: Bool = true
    public var hides: Bool = false
    public var createsNewApplicationInstance: Bool = false
    public var arguments: [String] = []
    public var environment: [String: String] = [:]
    public var appleEvent: NSAppleEventDescriptor? = nil
    public override init() { super.init() }
    public class func configuration() -> NSWorkspaceOpenConfiguration { return NSWorkspaceOpenConfiguration() }
}

@objc(NSWorkspace)
open class NSWorkspace: NSObject {
    private static let _shared: NSWorkspace? = NSWorkspace()
    private var _bundleCache: [String: BundleP21App] = [:]
    private var _lastLaunched: NSRunningApplication? = nil
    private var _launchedURLs: [URL] = []
    private var _openedURLs: [URL] = []
    private var _recycled: [URL] = []
    public var notificationCenter: NSNotificationCenter = NSNotificationCenter.defaultCenter()

    public struct BundleP21App {
        public var url: URL
        public var bundleIdentifier: String
        public var name: String
        public var executable: URL?
    }

    public class func sharedWorkspace() -> NSWorkspace { return _shared! }
    public override init() { super.init() }

    /// Snapshot of the window server's process table.
    public var runningApplications: [NSRunningApplication] {
        let n = Int(_wsAppCount())
        var out: [NSRunningApplication] = []
        for i in 0..<n {
            var info = [Int64](repeating: 0, count: 5)
            if _wsAppInfo(Int32(i), &info) != 0 { continue }
            let name = _wsReadString { p, c in _wsAppText(Int32(i), 0, p, c) }
            let bid = _wsReadString { p, c in _wsAppText(Int32(i), 1, p, c) }
            out.append(NSRunningApplication(pid: Int32(info[0]), name: name, bundleID: bid, active: info[1] != 0, hidden: info[2] != 0))
        }
        return out
    }
    public var frontmostApplication: NSRunningApplication? {
        return runningApplications.first { $0.active } ?? runningApplications.last
    }
    public func activeApplication() -> [AnyHashable : Any]? { return nil }
    public var menuBarOwningApplication: NSRunningApplication? { return frontmostApplication }
    public var menuBarVisible: Bool { return true }
    public var fileLabels: [String] = ["Red", "Orange", "Yellow", "Green", "Blue", "Purple", "Gray"]
    public var fileLabelColors: [NSColor] = [NSColor(cg: CGColor(red: 1, green: 0, blue: 0, alpha: 1))]

    public func launchApplication(_ app: NSRunningApplication) -> Bool {
        return app.activate()
    }

    /// Launch an app bundle (or executable) by URL.  On the darwulator runtime
    /// this registers the bundle's process in the window server process table
    /// (so `runningApplications` sees it and activation/focus works) and fires
    /// the NSWorkspace launch notifications; the real process launch is done by
    /// the host/easyos service manager, which is out of process scope here.
    @discardableResult
    public func launchApplication(at url: URL, options: Int, configuration: NSWorkspaceOpenConfiguration?) -> NSRunningApplication {
        let app = bundleInfo(at: url)
        let nextPid = Int32((runningApplications.map { Int($0.pid) }.max() ?? 0) + 1)
        let pid = max(2, nextPid)
        _ = app
        var cs = _wsCStr(bundleInfo(at: url).name)
        var bs = _wsCStr(bundleInfo(at: url).bundleIdentifier)
        _ = _wsRegisterApp(pid, &cs, &bs)
        if configuration?.activates ?? true { _ = _wsAppActivate(pid) }
        let running = NSRunningApplication(pid: pid, name: bundleInfo(at: url).name, bundleID: bundleInfo(at: url).bundleIdentifier, active: configuration?.activates ?? true, hidden: configuration?.hides ?? false)
        _lastLaunched = running
        _launchedURLs.append(url)
        _bundleCache[url.path] = bundleInfo(at: url)
        notificationCenter.postNotificationName(NSString(utf8String: NSWorkspaceDidLaunchApplicationNotification))
        return running
    }
    public func launchApplication(at url: URL, options: [String: Any], configuration: NSWorkspaceOpenConfiguration?, completionHandler: ((NSRunningApplication?, Error?) -> Void)?) {
        let app = launchApplication(at: url, options: 0, configuration: configuration)
        completionHandler?(app, nil)
    }
    public func openApplication(at url: URL, configuration: NSWorkspaceOpenConfiguration, completionHandler: ((NSRunningApplication?, Error?) -> Void)?) {
        let app = launchApplication(at: url, options: 0, configuration: configuration)
        completionHandler?(app, nil)
    }

    /// Open a URL / file. Files are "opened" by recording them and posting
    /// NSWorkspaceDidLaunchApplicationNotification; http(s) URLs go through
    /// NSAppleEventManager's kAEGetURL handler when one is registered.
    @discardableResult
    public func open(_ url: URL) -> Bool {
        // `.webloc` (web location) files are property lists with a `URL`
        // string; opening one opens the URL it points at (Apple's behaviour),
        // including through NSAppleEventManager's kAEGetURL path.
        if url.pathExtension.lowercased() == "webloc", let target = _dwReadWebloc(url) {
            return open(target)
        }
        _openedURLs.append(url)
        let scheme = url.scheme ?? "file"
        if scheme == "http" || scheme == "https" {
            let ev = NSAppleEventDescriptor.descriptor(withURL: url)
            _ = NSAppleEventManager.sharedAppleEventManager().dispatchEvent(
                eventClass: AEEventClassConstants.kInternetEventClass,
                eventID: AEEventIDConstants.kAEGetURL,
                event: ev)
        } else {
            let desc = NSAppleEventDescriptor.listDescriptor()
            desc.insert(NSAppleEventDescriptor.descriptor(withURL: url), atIndex: 1)
            _ = NSAppleEventManager.sharedAppleEventManager().dispatchEvent(
                eventClass: AEEventClassConstants.kCoreEventClass,
                eventID: AEEventIDConstants.kAEOpenDocuments,
                event: desc)
        }
        notificationCenter.postNotificationName(NSString(utf8String: NSWorkspaceDidLaunchApplicationNotification))
        return true
    }
    @discardableResult
    public func open(_ url: URL, options: [String: Any], configuration: NSWorkspaceOpenConfiguration?, completionHandler: ((NSRunningApplication?, Error?) -> Void)?) {
        _ = open(url)
        completionHandler?(nil, nil)
    }
    @discardableResult
    public func openFile(_ fullPath: String) -> Bool { return open(URL(fileURLWithPath: fullPath)) }
    @discardableResult
    public func openFile(_ fullPath: String, withApplication appName: String) -> Bool {
        return open(URL(fileURLWithPath: fullPath))
    }
    @discardableResult
    public func selectFile(_ fullPath: String?, inFileViewerRootedAtPath rootFullPath: String) -> Bool {
        if let p = fullPath { _openedURLs.append(URL(fileURLWithPath: p)) }
        return true
    }
    @discardableResult
    public func reveal(_ url: URL) -> Bool { return selectFile(url.path, inFileViewerRootedAtPath: "") }
    @discardableResult
    public func activateFileViewerSelecting(_ fileURLs: [URL]) {
        _openedURLs.append(contentsOf: fileURLs)
    }
    @discardableResult
    public func recycle(_ urls: [URL]) -> [URL: URL] {
        _recycled.append(contentsOf: urls)
        var map: [URL: URL] = [:]
        for u in urls { map[u] = u }
        return map
    }
    public func hide() { if let f = frontmostApplication { _ = f.hide() } }
    public func unhideAllApplications() {
        for a in runningApplications { _ = a.unhide() }
    }
    public var launchedURLs: [URL] { return _launchedURLs }
    public var openedURLs: [URL] { return _openedURLs }
    public var recycledURLs: [URL] { return _recycled }
    public var lastLaunchedApplication: NSRunningApplication? { return _lastLaunched }

    /// Parse a bundle's Info.plist (Contents/Info.plist) and derive its name,
    /// identifier and executable path.
    public func bundleInfo(at url: URL) -> BundleP21App {
        let contents = url.appendingPathComponent("Contents")
        let infoPath = contents.appendingPathComponent("Info.plist")
        var bid = ""
        var name = url.deletingPathExtension().lastPathComponent
        var exe: URL? = nil
        if let data = NSData(contentsOfFile: infoPath.path) {
            if let plist = NSPropertyListSerialization.propertyList(with: data, options: 0, format: nil, error: nil) as? NSDictionary {
                if let b = plist.objectForKey(NSString(utf8String: "CFBundleIdentifier")) as? NSString { bid = String(cString: b.utf8String!) }
                if let n = plist.objectForKey(NSString(utf8String: "CFBundleName")) as? NSString { name = String(cString: n.utf8String!) }
                if let e = plist.objectForKey(NSString(utf8String: "CFBundleExecutable")) as? NSString {
                    exe = contents.appendingPathComponent("MacOS").appendingPathComponent(String(cString: e.utf8String!))
                }
            }
        }
        if exe == nil {
            let macos = contents.appendingPathComponent("MacOS")
            if let names = NSFileManager.defaultManager().contentsOfDirectory(atPath: macos.path) as? [String], let first = names.first {
                exe = macos.appendingPathComponent(first)
            }
        }
        return BundleP21App(url: url, bundleIdentifier: bid, name: name, executable: exe)
    }
    /// Locate an installed application bundle by bundle identifier in the
    /// system applications directories (plus `/dw/apps`).
    public func URLForApplication(withBundleIdentifier bundleIdentifier: String) -> URL? {
        let roots = ["/Applications", "/System/Applications", "/dw/apps"]
        for root in roots {
            let rootURL = URL(fileURLWithPath: root)
            let fm = NSFileManager.defaultManager()
            if let entries = fm.contentsOfDirectory(atPath: root) as? [String] {
                for e in entries where e.hasSuffix(".app") {
                    let u = rootURL.appendingPathComponent(e)
                    let info = bundleInfo(at: u)
                    if info.bundleIdentifier == bundleIdentifier { return u }
                }
            }
        }
        return nil
    }
}

// ---- Drag and drop --------------------------------------------------------

@objc(NSDraggingItem)
open class NSDraggingItem: NSObject {
    public let pasteboardWriter: AnyObject?
    public var draggingFrame: CGRect = .zero
    public var item: Any? = nil
    public var imageComponentsProvider: (() -> [Any])? = nil
    public init(pasteboardWriter: AnyObject?) { self.pasteboardWriter = pasteboardWriter; super.init() }
    public func setDraggingFrame(_ frame: CGRect, contents: Any?) { self.draggingFrame = frame; self.item = contents }
}

@objc(NSDraggingSession)
open class NSDraggingSession: NSObject {
    public weak var sourceView: NSView?
    public var draggingLocation: CGPoint = .zero
    public var draggingPasteboard: NSPasteboard = NSPasteboard(name: "drag")
    public var animatesToStartingPositionsOnCancelOrFail: Bool = true
    public var draggingFormation: Int = 0
    public var enumerateDraggingItemsOptions: [String: Any] = [:]
    public var items: [NSDraggingItem] = []
    public var ended: Bool = false
    public var result: Int = 0
    public override init() { super.init() }
}

public protocol NSDraggingSource: NSObjectProtocol {
    func draggingSession(_ session: NSDraggingSession, sourceOperationMaskFor context: NSDraggingContext) -> NSDragOperation
    func draggingSession(_ session: NSDraggingSession, willBeginAt screenPoint: NSPoint)
    func draggingSession(_ session: NSDraggingSession, movedTo screenPoint: NSPoint)
    func draggingSession(_ session: NSDraggingSession, endedAt screenPoint: NSPoint, operation: NSDragOperation)
    func ignoreModifierKeys(for session: NSDraggingSession) -> Bool
}
public extension NSDraggingSource {
    func draggingSession(_ session: NSDraggingSession, sourceOperationMaskFor context: NSDraggingContext) -> NSDragOperation { return .every }
    func draggingSession(_ session: NSDraggingSession, willBeginAt screenPoint: NSPoint) {}
    func draggingSession(_ session: NSDraggingSession, movedTo screenPoint: NSPoint) {}
    func draggingSession(_ session: NSDraggingSession, endedAt screenPoint: NSPoint, operation: NSDragOperation) {}
    func ignoreModifierKeys(for session: NSDraggingSession) -> Bool { return false }
}

public protocol NSDraggingDestination: AnyObject {
    func draggingEntered(_ sender: NSDraggingInfo) -> Int
    func draggingUpdated(_ sender: NSDraggingInfo) -> Int
    func draggingExited(_ sender: NSDraggingInfo?)
    func prepareForDragOperation(_ sender: NSDraggingInfo) -> Bool
    func performDragOperation(_ sender: NSDraggingInfo) -> Bool
    func concludeDragOperation(_ sender: NSDraggingInfo?)
    func draggingEnded(_ sender: NSDraggingInfo)
}
public extension NSDraggingDestination {
    func draggingEntered(_ sender: NSDraggingInfo) -> Int { return 1 }
    func draggingUpdated(_ sender: NSDraggingInfo) -> Int { return 1 }
    func draggingExited(_ sender: NSDraggingInfo?) {}
    func prepareForDragOperation(_ sender: NSDraggingInfo) -> Bool { return true }
    func performDragOperation(_ sender: NSDraggingInfo) -> Bool { return true }
    func concludeDragOperation(_ sender: NSDraggingInfo?) {}
    func draggingEnded(_ sender: NSDraggingInfo) {}
}

@objc(NSDraggingInfo)
open class NSDraggingInfo: NSObject {
    public let draggingPasteboard: NSPasteboard
    public let draggingLocation: CGPoint
    public let draggingSourceOperationMask: Int
    public let draggingSequenceNumber: Int
    public let numberOfValidItemsForDrop: Int
    public weak var draggingSource: AnyObject? = nil
    public var draggingFormation: Int = 0
    public var animatesToDestination: Bool = false
    public init(pasteboard: NSPasteboard, location: CGPoint, sourceMask: Int = 1, sequence: Int = 1, validItems: Int = 1) {
        self.draggingPasteboard = pasteboard
        self.draggingLocation = location
        self.draggingSourceOperationMask = sourceMask
        self.draggingSequenceNumber = sequence
        self.numberOfValidItemsForDrop = validItems
        super.init()
    }
    public func slidingImageComponents() -> [Any] { return [] }
    public func enumerateDraggingItems(options: [String: Any], for view: NSView?, classes: [AnyClass], searchOptions: [String: Any], using block: (NSDraggingItem, Int, UnsafeMutablePointer<Int32>) -> Void) {}
    public var draggedTypes: [String] = []
}

// ---- NSWindow / NSMenu / NSPasteboard window-server synchronization ------

extension NSWindow {
    /// Window-server id (0 until synced).
    public var _wsID: UInt64 {
        get { return UInt64((_p21WinStore["id-\(windowNumber)"] as? UInt64) ?? 0) }
        set { _p21WinStore["id-\(windowNumber)"] = newValue }
    }
    public func _wsSync() {
        let pid = _wsGetpid()
        if _wsID == 0 {
            var t = _wsCStr(title)
            let id = t.withUnsafeBufferPointer { p in
                _wsWindowCreate(pid, p.baseAddress, Int32(frame.origin.x), Int32(frame.origin.y), Int32(frame.size.width), Int32(frame.size.height), Int32(styleMask))
            }
            _wsID = id
            if id != 0 {
                _wsWindowSetVisible(id, 0)
                _wsWindowSetAcceptDrop(id, isDraggingDestination ? 1 : 0)
            }
        }
        let id = _wsID
        if id == 0 { return }
        var t = _wsCStr(title)
        _ = t.withUnsafeBufferPointer { p in
            _wsWindowUpdate(id, p.baseAddress, Int32(frame.origin.x), Int32(frame.origin.y), Int32(frame.size.width), Int32(frame.size.height), Int32(level))
        }
        _wsWindowSetVisible(id, isVisible && !isMiniaturized ? 1 : 0)
        if isMiniaturized != _p21WasMinimized { _wsWindowMinimize(id, isMiniaturized ? 1 : 0); _p21WasMinimized = isMiniaturized }
        if isZoomed != _p21WasZoomed { _wsWindowZoom(id, isZoomed ? 1 : 0); _p21WasZoomed = isZoomed }
        if isKeyWindow { _wsWindowFocus(id) }
        if isMainWindow { _wsWindowSetMain(id, 1) }
        let content = self._wsSnapshotPixels
        if !content.isEmpty {
            content.withUnsafeBufferPointer { p in
                _ = _wsWindowSetPixels(id, Int32(Int(frame.size.width)), Int32(Int(frame.size.height) - Int(_wsTitleBarHeight())), p.baseAddress, content.count)
            }
        }
    }
    private var _wsSnapshotPixels: [UInt8] {
        get {
            let w = Int(frame.size.width), h = Int(frame.size.height) - Int(_wsTitleBarHeight())
            if w <= 0 || h <= 0 { return [] }
            let ctx = CGContext(width: w, height: h)
            contentView.renderInto(ctx)
            return ctx.rasterize()
        }
    }
    public func _wsClose() {
        let id = _wsID
        if id != 0 {
            _ = _wsWindowClose(id)
            _wsID = 0
            _p21WinStore["id-\(windowNumber)"] = nil
        }
    }
    public var isDraggingDestination: Bool {
        get { return (_p21WinStore["acceptDrop-\(windowNumber)"] as? Bool) ?? false }
        set { _p21WinStore["acceptDrop-\(windowNumber)"] = newValue; if _wsID != 0 { _wsWindowSetAcceptDrop(_wsID, newValue ? 1 : 0) } }
    }
}

// A small store shared by the P21 extension (kept outside the class body via
// a global so the NSWindow stored-property layout stays unchanged).
public var _p21WinStore: [String: Any] = [:]
public var _p21WasMinimized: Bool = false
public var _p21WasZoomed: Bool = false

extension NSApplication {
    /// Register this process with the window server (name + bundle id) and
    /// publish the main menu.  Called from `run()` on first launch.
    public func _wsRegister() {
        let info = NSBundle.mainBundle().infoDictionaryValue()
        var name = "App"
        var bid = ""
        if let n = info?.objectForKey(NSString(utf8String: "CFBundleName")) as? NSString { name = String(cString: n.utf8String!) }
        if let b = info?.objectForKey(NSString(utf8String: "CFBundleIdentifier")) as? NSString { bid = String(cString: b.utf8String!) }
        var cs = _wsCStr(name)
        var bs = _wsCStr(bid)
        _ = _wsRegisterApp(_wsGetpid(), &cs, &bs)
        if appName == "App" { appName = name }
        _wsSyncMenu()
    }
    /// Push the current mainMenu into the window server menu bar.
    public func _wsSyncMenu() {
        var app = _wsCStr(appName)
        app.withUnsafeBufferPointer { p in _wsMenuClear(p.baseAddress) }
        guard let menu = mainMenu else { return }
        func addItem(_ it: NSMenuItem) {
            if it.isSeparatorItem {
                _ = _wsMenuAdd(nil, nil, nil, 1)
                return
            }
            var t = _wsCStr(it.title)
            var a = _wsCStr(it.action ?? "")
            var k = _wsCStr(it.keyEquivalent)
            let flags: Int32 = (it.isEnabled ? 0 : 2) | (it.state != 0 ? 4 : 0)
            t.withUnsafeBufferPointer { tp in
                a.withUnsafeBufferPointer { ap in
                    k.withUnsafeBufferPointer { kp in
                        _ = _wsMenuAdd(tp.baseAddress, ap.baseAddress, kp.baseAddress, flags)
                    }
                }
            }
            if let sub = it.submenu {
                for s in sub.items { addItem(s) }
            }
        }
        for it in menu.items { addItem(it) }
        // Also expose items of top-level submenus (app menu, File, Edit...).
        for it in menu.items {
            if let sub = it.submenu {
                for s in sub.items {
                    if s.isSeparatorItem { _ = _wsMenuAdd(nil, nil, nil, 1) }
                    else {
                        var t = _wsCStr(s.title)
                        var a = _wsCStr(s.action ?? "")
                        var k = _wsCStr(s.keyEquivalent)
                        let flags: Int32 = (s.isEnabled ? 0 : 2) | (s.state != 0 ? 4 : 0)
                        t.withUnsafeBufferPointer { tp in
                            a.withUnsafeBufferPointer { ap in
                                k.withUnsafeBufferPointer { kp in
                                    _ = _wsMenuAdd(tp.baseAddress, ap.baseAddress, kp.baseAddress, flags)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    /// Select a menu item in the window server menu bar by index and dispatch
    /// its action in-app.
    public func _wsPerformMenuSelection(_ index: Int) -> Bool {
        let ok = _wsMenuSelect(Int32(index)) != 0
        if !ok { return false }
        let action = _wsReadString { p, c in _wsMenuItemText(Int32(index), 1, p, c) }
        if action.isEmpty { return true }
        // Find the matching NSMenuItem (target-aware, like performKeyEquivalent).
        var found: NSMenuItem? = nil
        func walk(_ menu: NSMenu) {
            for it in menu.items {
                if it.action == action && found == nil { found = it }
                if let sub = it.submenu { walk(sub) }
            }
        }
        if let m = mainMenu { walk(m) }
        if let it = found {
            if let t = it.target, _responds(t, action) {
                _ = _sendSelector(t, action, it)
                return true
            }
            if let sub = it.submenu { _ = sub; return true }
        }
        return sendAction(action, to: nil, from: found)
    }
    /// Push queued window-server input events into the NSApplication event
    /// queue as NSEvents and dispatch them.  Returns the number processed.
    @discardableResult
    public func _wsPumpEvents() -> Int {
        var n = 0
        while _wsEventPopRaw() {
            let e = _p21LastEvent
            if e.imeKind == 11 || e.imeKind == 12 {
                // IME composition / commit from the input method: deliver to the
                // key window's first responder (NSTextInputClient or NSTextView).
                _ = _dwDeliverIME(kind: e.imeKind, text: e.imeText)
                n += 1
                continue
            }
            let winObj = windows.first { $0.windowNumber == Int(e.winNum) } ?? keyWindow
            let ev = NSEvent(type: e.type, location: e.local, modifierFlags: e.flags, windowNumber: e.winNum, characters: e.chars, charactersIgnoringModifiers: e.chars, keyCode: e.keyCode)
            ev.windowRef = winObj
            // Alt+F4 closes the key window (windowing hot key).
            if e.type == .keyDown && e.keyCode == 0x3d && e.flags.contains(.option) {
                keyWindow?.performClose(nil)
                n += 1
                continue
            }
            // Global hot keys (RegisterHotKey equivalent) fire on keyDown.
            if e.type == .keyDown {
                let hk = _dwHotKeyFire(Int32(e.keyCode), Int32(bitPattern: UInt32(truncatingIfNeeded: e.flags.rawValue)))
                if hk != 0 { _dwHotKeyFired(hk); n += 1; continue }
            }
            postEvent(ev)
            sendEvent(ev)
            n += 1
        }
        return n
    }
}

public struct _P21RawEvent {
    public var winNum: Int = 0
    public var type: NSEvent.EventType = .applicationDefined
    public var local: CGPoint = .zero
    public var global: CGPoint = .zero
    public var keyCode: UInt16 = 0
    public var flags: NSEvent.ModifierFlags = []
    public var chars: String = ""
    public var imeKind: Int = 0 // 11 = marked (composing), 12 = commit
    public var imeText: String = ""
}
public var _p21LastEvent = _P21RawEvent()

private func _wsEventPopRaw() -> Bool {
    var out = [Int64](repeating: 0, count: 9)
    if _wsEventPop(&out) == 0 { return false }
    let win = UInt64(bitPattern: out[0])
    let kind = Int(out[1])
    let lx = Double(bitPattern: UInt64(bitPattern: out[2]))
    let ly = Double(bitPattern: UInt64(bitPattern: out[3]))
    let gx = Double(bitPattern: UInt64(bitPattern: out[4]))
    let gy = Double(bitPattern: UInt64(bitPattern: out[5]))
    let code = Int32(truncatingIfNeeded: out[6])
    let flagsRaw = Int32(truncatingIfNeeded: out[7])
    let chBytes = UInt64(bitPattern: out[8])
    var chars = ""
    for i in 0..<4 {
        let b = UInt8((chBytes >> UInt64(8 * i)) & 0xff)
        if b != 0 { chars.unicodeScalars.append(UnicodeScalar(b)) }
    }
    var e = _P21RawEvent()
    e.local = CGPoint(x: lx, y: ly)
    e.global = CGPoint(x: gx, y: gy)
    e.keyCode = UInt16(truncatingIfNeeded: code)
    e.flags = NSEvent.ModifierFlags(rawValue: UInt(bitPattern: Int(flagsRaw)))
    e.chars = chars
    switch kind {
    case 1: e.type = .leftMouseDown
    case 2: e.type = .leftMouseUp
    case 3: e.type = .rightMouseDown
    case 4: e.type = .rightMouseUp
    case 5: e.type = .mouseMoved
    case 6: e.type = .leftMouseDragged
    case 7: e.type = .keyDown
    case 8: e.type = .keyUp
    case 9: e.type = .scrollWheel
    case 10: e.type = .flagsChanged
    case 11, 12:
        e.type = .applicationDefined
        e.imeKind = kind
        e.imeText = _dwIMEGetText(kind == 11 ? 0 : 1)
    default: e.type = .applicationDefined
    }
    // map winsrv window id to AppKit windowNumber
    let app = NSApplication.sharedApplication()
    if let w = app.windows.first(where: { $0._wsID == win }) { e.winNum = w.windowNumber }
    else if let w = app.keyWindow { e.winNum = w.windowNumber }
    _p21LastEvent = e
    return true
}

// ---- Window server scene presentation / verification helpers ---------------

public final class _DWWindowServer {
    public static let shared = _DWWindowServer()
    public init() {}
    /// Composite the desktop scene at (w,h) and present it to `fb`.
    @discardableResult
    public func presentScene(to fb: CGFramebuffer, width: Int, height: Int) -> Bool {
        let n = width * height * 4
        var buf = [UInt8](repeating: 0, count: n)
        let r = buf.withUnsafeMutableBufferPointer { p in _wsComposite(p.baseAddress, p.count, Int32(width), Int32(height)) }
        if r != n { return false }
        return fb.presentPixels(buf, srcWidth: width, srcHeight: height, flipY: false)
    }
    public func composite(width: Int, height: Int) -> [UInt8] {
        let n = width * height * 4
        var buf = [UInt8](repeating: 0, count: n)
        _ = buf.withUnsafeMutableBufferPointer { p in _wsComposite(p.baseAddress, p.count, Int32(width), Int32(height)) }
        return buf
    }
    public func pixel(x: Int, y: Int, width: Int, height: Int) -> (r: UInt8, g: UInt8, b: UInt8, a: UInt8) {
        var out = [UInt8](repeating: 0, count: 4)
        _ = _wsScenePixel(Int32(width), Int32(height), Int32(x), Int32(y), &out)
        return (out[0], out[1], out[2], out[3])
    }
    public func menuBarHeight() -> Int { return Int(_wsMenuBarHeight()) }
    public func titleBarHeight() -> Int { return Int(_wsTitleBarHeight()) }
    public func dockHeight() -> Int { return Int(_wsDockHeight()) }
    public func reset() { _wsReset() }
}

// ---- NSPasteboard window-server sync --------------------------------------

extension NSPasteboard {
    /// Publish the current pasteboard contents to the system clipboard.
    public func _wsPublish() {
        if name != "Apple CFPasteboard general" && name != "Apple CFPasteboard drag" { return }
        _ = _wsClipboardClear()
        for (k, v) in _items.first ?? [:] {
            if let s = v as? NSString, let p = s.utf8String {
                var kind = _wsCStr(k.rawValue)
                let bytes = Array(String(cString: p).utf8)
                kind.withUnsafeBufferPointer { kp in
                    _ = _wsClipboardSet(kp.baseAddress, bytes, bytes.count)
                }
            } else if let d = v as? NSData, let p = d.bytes() {
                var kind = _wsCStr(k.rawValue)
                let bytes = (0..<d.length).map { p[$0] }
                kind.withUnsafeBufferPointer { kp in
                    _ = _wsClipboardSet(kp.baseAddress, bytes, bytes.count)
                }
            }
        }
    }
    /// Pull the system clipboard into this pasteboard (if present).
    public func _wsPull() -> Bool {
        let n = Int(_wsClipboardTypes())
        if n <= 0 { return false }
        _items = [[:]]
        types = []
        for i in 0..<n {
            let kind = _wsReadString { p, c in _wsClipboardTypeAt(Int32(i), p, c) }
            let data = _wsClipboardData(kind)
            let t = NSPasteboardType(kind)
            if kind.contains("string") || kind.contains("utf8") {
                let s = String(decoding: data, as: UTF8.self)
                _items[0][t] = NSString(utf8String: s)
            } else {
                _items[0][t] = NSData(bytes: data, count: data.count)
            }
            types.append(t)
        }
        changeCount = Int(_wsClipboardChangeCount())
        return true
    }
}

private func _wsClipboardData(_ kind: String) -> [UInt8] {
    var k = _wsCStr(kind)
    let need = k.withUnsafeBufferPointer { p in _wsClipboardGet(p.baseAddress, nil, 0) }
    if need <= 0 { return [] }
    var buf = [UInt8](repeating: 0, count: Int(need))
    _ = k.withUnsafeBufferPointer { p in _wsClipboardGet(p.baseAddress, &buf, buf.count) }
    return buf
}

// ---- NSView dragging registration / window-server focus helpers -----------

extension NSView {
    public func registerForDraggedTypes(_ newTypes: [NSPasteboardType]) {
        window?.isDraggingDestination = true
        _p21WinStore["dragTypes-\(ObjectIdentifier(self).hashValue)"] = newTypes
    }
    public func unregisterDraggedTypes() {
        _p21WinStore["dragTypes-\(ObjectIdentifier(self).hashValue)"] = nil
    }
    public var registeredDraggedTypes: [NSPasteboardType] {
        return (_p21WinStore["dragTypes-\(ObjectIdentifier(self).hashValue)"] as? [NSPasteboardType]) ?? []
    }
    /// Start a drag session from this view.  The drag payload is written to the
    /// system drag pasteboard and the window server drag session; returns the
    /// session (which is ended explicitly via `_wsEndDrag` or by a drop).
    public func beginDraggingSession(with items: [NSDraggingItem], event: NSEvent, source: AnyObject?) -> NSDraggingSession {
        let session = NSDraggingSession()
        session.sourceView = self
        session.items = items
        session.draggingPasteboard = NSPasteboard(name: "drag")
        var kind = "public.utf8-plain-text"
        var data: [UInt8] = []
        for it in items {
            if let s = it.pasteboardWriter as? String { data = Array(s.utf8); kind = NSPasteboardType.string.rawValue }
            else if let s = it.pasteboardWriter as? NSString { data = Array(String(cString: s.utf8String!).utf8); kind = NSPasteboardType.string.rawValue }
        }
        var k = _wsCStr(kind)
        k.withUnsafeBufferPointer { p in _ = _wsDragBegin(p.baseAddress, data, data.count) }
        _ = session
        return session
    }
    /// Complete a drag at screen point (x,y): the window server resolves the
    /// drop target; returns its window id.
    @discardableResult
    public func _wsEndDrag(at point: CGPoint) -> UInt64 {
        return _wsDragDrop(Int32(point.x), Int32(point.y))
    }
}

// ---- P1.0: application startup assembly -------------------------------
/// ObjC-side delegate object set by `_dwWireAppDelegate` (the app's
/// *AppDelegate class usually conforms to Apple's ObjC protocol, not our
/// Swift protocol); dispatched by selector.  Kept as a module global (not a
/// stored property on NSApplication) so NSApplication's class layout stays
/// ABI-compatible with clients compiled against older AppKit.swiftmodule.
nonisolated(unsafe) public var _dwAppDelegateObject: AnyObject? = nil
@_silgen_name("dw_objc_find_class_suffix") func _objcFindClassSuffix(_ suffix: UnsafePointer<CChar>?) -> UnsafeMutableRawPointer?
@_silgen_name("dw_objc_alloc_init") func _objcAllocInit(_ cls: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer?

/// Instantiate the app's main application delegate (a class whose name ends
/// with "AppDelegate") and install it on the shared application.  Real macOS
/// does this from the main storyboard / NSPrincipalClass; we look the class up
/// in the ObjC registry, alloc+init it, and assign `NSApplication.delegate`.
public func _dwWireAppDelegate() -> Bool {
    let app = NSApplication.sharedApplication()
    if app.delegate != nil { return true }
    guard let cls = "AppDelegate".withCString({ _objcFindClassSuffix($0) }) else { return false }
    guard let raw = _objcAllocInit(cls) else { return false }
    let obj = Unmanaged<AnyObject>.fromOpaque(UnsafeRawPointer(raw)).takeUnretainedValue()
    _dwAppDelegateObject = obj
    app.delegate = (obj as? any NSApplicationDelegate)
    return true
}

/// Build a default main menu (app menu + Edit/Window/Help) when the app has
/// none (storyboard MainMenu.nib decoding is a later step).
public func _dwInstallDefaultMenu() {
    let app = NSApplication.sharedApplication()
    if app.mainMenu != nil { return }
    let main = NSMenu(title: "MainMenu")
    let appItem = NSMenuItem()
    let appMenu = NSMenu(title: app.appName)
    appMenu.addItemWithTitle("About \(app.appName)", action: "orderFrontStandardAboutPanel:", keyEquivalent: "")
    appMenu.addItem(NSMenuItem.separator())
    appMenu.addItemWithTitle("Quit \(app.appName)", action: "terminate:", keyEquivalent: "q")
    appItem.submenu = appMenu
    main.addItem(appItem)
    let editItem = NSMenuItem()
    let editMenu = NSMenu(title: "Edit")
    editMenu.addItemWithTitle("Cut", action: "cut:", keyEquivalent: "x")
    editMenu.addItemWithTitle("Copy", action: "copy:", keyEquivalent: "c")
    editMenu.addItemWithTitle("Paste", action: "paste:", keyEquivalent: "v")
    editMenu.addItemWithTitle("Select All", action: "selectAll:", keyEquivalent: "a")
    editItem.submenu = editMenu
    main.addItem(editItem)
    let winItem = NSMenuItem()
    let winMenu = NSMenu(title: "Window")
    winMenu.addItemWithTitle("Minimize", action: "performMiniaturize:", keyEquivalent: "m")
    winMenu.addItemWithTitle("Zoom", action: "performZoom:", keyEquivalent: "")
    winItem.submenu = winMenu
    main.addItem(winItem)
    app.setMainMenu(main)
}
