@_exported import Foundation
@_exported import CoreGraphics
@_exported import QuartzCore

public typealias NSRect = CGRect
public typealias NSPoint = CGPoint
public typealias NSSize = CGSize

// ---- NSColor ----

@objc(NSColor)
public class NSColor: NSObject {
    public var cgColorValue: CGColor
    public init(cg: CGColor) { self.cgColorValue = cg; super.init() }
    public override init() { self.cgColorValue = CGColor(red: 0, green: 0, blue: 0, alpha: 1); super.init() }
    private static func make(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> NSColor {
        return NSColor(cg: CGColor(red: r, green: g, blue: b, alpha: a))
    }
    public static let black = make(0, 0, 0)
    public static let white = make(1, 1, 1)
    public static let red = make(1, 0, 0)
    public static let green = make(0, 1, 0)
    public static let blue = make(0, 0, 1)
    public static let yellow = make(1, 1, 0)
    public static let orange = make(1, 0.5, 0)
    public static let purple = make(0.5, 0, 0.5)
    public static let gray = make(0.5, 0.5, 0.5)
    public static let darkGray = make(0.33, 0.33, 0.33)
    public static let lightGray = make(0.66, 0.66, 0.66)
    public static let clear = make(0, 0, 0, 0)
    public static let labelColor = make(0, 0, 0)
    public static let secondaryLabelColor = make(0.4, 0.4, 0.4)
    public static let controlBackgroundColor = make(0.95, 0.95, 0.95)
    public static let windowBackgroundColor = make(0.93, 0.93, 0.93)
    public static let textBackgroundColor = make(1, 1, 1)
    public static let systemBlue = make(0, 0.478, 1)
    public static let systemRed = make(1, 0.231, 0.188)
    public static let systemGreen = make(0.204, 0.78, 0.349)
    public static let selectedContentBackgroundColor = make(0.0, 0.4, 0.8)

    public class func colorWithCalibratedRed(_ r: CGFloat, green g: CGFloat, blue b: CGFloat, alpha a: CGFloat) -> NSColor {
        return NSColor(cg: CGColor(red: r, green: g, blue: b, alpha: a))
    }
    
    public class func colorWithRed(_ r: CGFloat, green g: CGFloat, blue b: CGFloat, alpha a: CGFloat) -> NSColor {
        return NSColor(cg: CGColor(red: r, green: g, blue: b, alpha: a))
    }
    
    public class func colorWithWhite(_ w: CGFloat, alpha a: CGFloat) -> NSColor {
        return NSColor(cg: CGColor(gray: w, alpha: a))
    }
    public class func colorWithCGColor(_ c: UnsafeRawPointer?) -> NSColor { return NSColor() }

    public var redComponent: CGFloat { return cgColorValue.components.count > 2 ? cgColorValue.components[0] : cgColorValue.components[0] }
    public var greenComponent: CGFloat { return cgColorValue.components.count > 2 ? cgColorValue.components[1] : cgColorValue.components[0] }
    public var blueComponent: CGFloat { return cgColorValue.components.count > 2 ? cgColorValue.components[2] : cgColorValue.components[0] }
    public var alphaComponent: CGFloat { return cgColorValue.alpha }
    public func withAlphaComponent(_ a: CGFloat) -> NSColor {
        let c = cgColorValue.components
        if c.count >= 4 { return NSColor(cg: CGColor(red: c[0], green: c[1], blue: c[2], alpha: a)) }
        return NSColor(cg: CGColor(gray: c[0], alpha: a))
    }
    public func toCGColor() -> CGColor { return cgColorValue }
    public var isEqualColor: Bool { return true }
    public func isEqual(_ other: NSColor) -> Bool {
        let a = cgColorValue.components, b = other.cgColorValue.components
        if a.count != b.count { return false }
        for i in 0..<a.count { if abs(a[i] - b[i]) > 0.0001 { return false } }
        return true
    }
    /// Hex representation like "rrggbb" (for tests / diagnostics).
    public var hexString: String {
        func h(_ v: CGFloat) -> String {
            let n = max(0, min(255, Int((v * 255).rounded())))
            let s = String(n, radix: 16)
            return s.count == 1 ? "0" + s : s
        }
        let c = cgColorValue.components
        if c.count >= 4 { return h(c[0]) + h(c[1]) + h(c[2]) }
        return h(c[0]) + h(c[0]) + h(c[0])
    }
}

// ---- NSFont ----

@objc(NSFont)
public class NSFont: NSObject {
    public var fontName: String
    public var pointSize: CGFloat
    public var traits: [String]
    public init(name: String, size: CGFloat, traits: [String] = []) {
        self.fontName = name; self.pointSize = size; self.traits = traits
        super.init()
    }
    public static let systemFont = NSFont(name: ".SFNS-Regular", size: 13)
    public static let labelFont = NSFont(name: ".SFNS-Regular", size: 13)
    public static let boldSystemFont = NSFont(name: ".SFNS-Bold", size: 13)
    public class func systemFontOfSize(_ size: CGFloat) -> NSFont {
        return NSFont(name: ".SFNS-Regular", size: size)
    }
    public class func boldSystemFontOfSize(_ size: CGFloat) -> NSFont {
        return NSFont(name: ".SFNS-Bold", size: size)
    }
    public class func fontWithName(_ name: String?, size: CGFloat) -> NSFont? {
        return NSFont(name: name ?? "Helvetica", size: size)
    }
    public var isBold: Bool { return fontName.contains("Bold") || traits.contains("bold") }
    public var isItalic: Bool { return traits.contains("italic") }
    public func width(of text: String) -> CGFloat {
        // Rough proportional estimate: 0.55 em for ASCII, 1 em otherwise.
        var w: CGFloat = 0
        for ch in text { w += ch.unicodeScalars.first!.value < 128 ? pointSize * 0.55 : pointSize }
        return w
    }
}

// ---- NSResponder / NSApplication ----

@objc(NSResponder)
public class NSResponder: NSObject {
    public var nextResponder: NSResponder? = nil
    public override init() { super.init() }
}

@objc(NSApplication)
public class NSApplication: NSResponder {
    private static var _shared: NSApplication? = nil
    public var delegate: AnyObject? = nil
    public var windows: [NSWindow] = []
    public var mainWindow: NSWindow? = nil
    public var keyWindow: NSWindow? = nil
    public var isRunning: Bool = false
    public var activationPolicy: Int = 0 // 0 regular, 1 accessory, 2 prohibited
    public var events: [String] = []
    public var appName: String = "App"

    public class func sharedApplication() -> NSApplication {
        if let s = _shared { return s }
        let s = NSApplication()
        _shared = s
        return s
    }
    public func setActivationPolicy(_ p: Int) -> Int32 { activationPolicy = p; return 1 }
    public func activateIgnoringOtherApps(_ flag: Int32) { _ = flag }
    public func run() {
        isRunning = true
        delegateRunLoop()
        // Single-shot headless run loop: dispatch one tick then return.
        if let d = delegate {
            _ = _sendSelector(d, "applicationDidFinishLaunching:")
        }
    }
    public func stop() { isRunning = false }
    public func terminate(_ sender: AnyObject?) { isRunning = false }
    public func finishLaunching() {}
    public func nextEventMatchingMask(_ mask: Int, until date: NSDate?, inMode mode: String?, dequeue deq: Int32) -> NSEvent? {
        return nil
    }
    public func sendEvent(_ e: NSEvent) { events.append(e.typeName) }
    public func postEvent(_ e: NSEvent) { events.append(e.typeName) }
    private func delegateRunLoop() {}

    public func setMainMenu(_ menu: NSMenu) { mainMenu = menu }
    public var mainMenu: NSMenu? = nil
}

@objc(NSControl)
public class NSControl: NSView {
    public var target: AnyObject? = nil
    public var action: String? = nil
    public var isEnabled: Bool = true
    public var stringValue: String = ""

    public func performClick(_ sender: AnyObject?) {
        _ = sender
        if let t = target, let a = action {
            _ = _sendSelector(t, a, self)
        }
    }
    public func setTarget(_ t: AnyObject?) { target = t }
    public func setAction(_ a: String?) { action = a }
    public func setStringValue(_ s: String?) { stringValue = s ?? "" }
    public func stringValueString() -> String { return stringValue }
    public func setEnabled(_ e: Int32) { isEnabled = e != 0 }
    public func isEnabledValue() -> Int32 { return isEnabled ? 1 : 0 }
}

@objc(NSButton)
public class NSButton: NSControl {
    public var title: String = ""
    public var isBordered: Bool = true
    public var buttonStyle: Int = 0
    
    public class func buttonWithTitle(_ title: String, target: AnyObject?, action: String?) -> NSButton {
        let b = NSButton()
        b.title = title
        b.target = target
        b.action = action
        return b
    }
    public func setTitle(_ t: String?) { title = t ?? "" }
    public func titleString() -> String { return title }
    public func setBordered(_ b: Int32) { isBordered = b != 0 }
}

@objc(NSTextField)
public class NSTextField: NSControl {
    public var placeholder: String = ""
    public var isEditable: Bool = true
    
    public class func textFieldWithString(_ s: String) -> NSTextField {
        let f = NSTextField()
        f.stringValue = s
        return f
    }
    public func setPlaceholderString(_ s: String?) { placeholder = s ?? "" }
    public func setEditable(_ e: Int32) { isEditable = e != 0 }
}

@objc(NSStackView)
public class NSStackView: NSView {
    public var orientation: Int = 0 // 0 horizontal, 1 vertical
    public var spacing: CGFloat = 8
    public var distribution: Int = 0
    public var alignment: Int = 0
    public func setOrientation(_ o: Int) { orientation = o }
    public func setSpacing(_ s: CGFloat) { spacing = s }
    public func addArrangedSubview(_ v: NSView) { addSubview(v) }
}

@objc(NSGridView)
public class NSGridView: NSView {
    public var rows: [[NSView]] = []
    
    public class func gridViewWithViews(_ views: NSArray) -> NSGridView {
        let g = NSGridView()
        let n = views.count()
        for i in 0..<n {
            if let a = views.objectAt(i) as? NSArray {
                var row: [NSView] = []
                for j in 0..<a.count() { if let v = a.objectAt(j) as? NSView { row.append(v) } }
                g.rows.append(row)
            }
        }
        return g
    }
    public func rowCount() -> Int { return rows.count }
    public func columnCount() -> Int { return rows.first?.count ?? 0 }
}

@objc(NSView)
public class NSView: NSResponder {
    public var frame: CGRect = .zero
    public var bounds: CGRect { return CGRect(origin: .zero, size: frame.size) }
    public var subviews: [NSView] = []
    public var superview: NSView? = nil
    public var isHidden: Bool = false
    public var wantsLayer: Bool = false
    public var layer: CALayer? = nil
    public var tag: Int = 0
    public var alphaValue: CGFloat = 1
    public var backgroundColor: NSColor? = nil
    public var isFlipped: Bool = false
    public var toolTip: String? = nil
    public var identifier: String? = nil
    public var needsDisplay: Bool = false

    public override init() { super.init() }
    
    public init(frame: CGRect) {
        self.frame = frame
        super.init()
    }
    public func addSubview(_ v: NSView) {
        v.removeFromSuperview()
        if let old = v.superview { old.subviews.removeAll { $0 === v } }
        v.superview = self
        subviews.append(v)
    }
    public func removeFromSuperview() {
        if let s = superview { s.subviews.removeAll { $0 === self } }
        superview = nil
    }
    public func setFrame(_ r: CGRect) { frame = r }
    public func frameValue() -> CGRect { return frame }
    public func setFrameOrigin(_ p: CGPoint) { frame.origin = p }
    public func setFrameSize(_ s: CGSize) { frame.size = s }
    public func setHidden(_ h: Int32) { isHidden = h != 0 }
    public func isHiddenValue() -> Int32 { return isHidden ? 1 : 0 }
    public func setWantsLayer(_ w: Int32) {
        wantsLayer = w != 0
        if wantsLayer && layer == nil { layer = CALayer() }
    }
    public func setNeedsDisplay(_ flag: Int32) { needsDisplay = flag != 0 }
    public func setAlphaValue(_ a: CGFloat) { alphaValue = a }
    public func setBackgroundColor(_ c: NSColor?) { backgroundColor = c }
    public func setToolTip(_ t: String?) { toolTip = t }
    public func setTag(_ t: Int) { tag = t }
    public func layerValue() -> CALayer? { return layer }
    public func subviewsArray() -> NSArray {
        let a = NSArray()
        for v in subviews { a.addObject(v) }
        return a
    }
    public func convertPoint(_ p: CGPoint, from: NSView?) -> CGPoint {
        guard let from else { return p }
        return CGPoint(x: p.x + from.frame.origin.x - frame.origin.x, y: p.y + from.frame.origin.y - frame.origin.y)
    }
    /// AppKit semantics: `p` is in the receiver's superview coordinates.
    public func hitTest(_ p: CGPoint) -> NSView? {
        if isHidden { return nil }
        let local = CGPoint(x: p.x - frame.origin.x, y: p.y - frame.origin.y)
        let b = CGRect(origin: .zero, size: frame.size)
        if !b.contains(local) { return nil }
        for v in subviews.reversed() {
            // A subview's superview is this view, so the point stays in this
            // view's bounds coordinates for the recursive call.
            if let h = v.hitTest(local) { return h }
        }
        return self
    }
    public func drawRect(_ dirty: CGRect) {
        _ = dirty
        if let bg = backgroundColor, let ctx = NSGraphicsContext.current() {
            ctx.cg.setFillColor(bg.cgColorValue)
            ctx.cg.fill(CGRect(origin: .zero, size: bounds.size))
        }
    }
    public func display() {}
    public func layoutSubtreeIfNeeded() {}
    /// Headless render of this view hierarchy into a CGContext.
    public func renderInto(_ ctx: CGContext, origin: CGPoint = .zero) {
        if isHidden { return }
        let abs = CGRect(x: origin.x + frame.origin.x, y: origin.y + frame.origin.y, width: frame.size.width, height: frame.size.height)
        if let bg = backgroundColor {
            ctx.saveGState()
            ctx.setFillColor(bg.cgColorValue)
            ctx.fill(abs)
            ctx.restoreGState()
        }
        for v in subviews { v.renderInto(ctx, origin: abs.origin) }
    }
}

// ---- NSGraphicsContext ----

@objc(NSGraphicsContext)
public class NSGraphicsContext: NSObject {
    public var cg: CGContext
    private static var _current: NSGraphicsContext? = nil
    public init(cg: CGContext) { self.cg = cg; super.init() }
    public class func current() -> NSGraphicsContext? {
        if let c = _current { return c }
        let c = NSGraphicsContext(cg: CGContext(width: 800, height: 600))
        _current = c
        return c
    }
    public class func setCurrent(_ c: NSGraphicsContext?) { _current = c }
    public class func graphicsContextWithCGContext(_ cg: CGContext) -> NSGraphicsContext {
        return NSGraphicsContext(cg: cg)
    }
    public func saveGraphicsState() { cg.saveGState() }
    public func restoreGraphicsState() { cg.restoreGState() }
    public func flushGraphics() { cg.flush() }
    public func cgContext() -> CGContext { return cg }
}

public func NSRectFill(_ r: CGRect) {
    guard let ctx = NSGraphicsContext.current() else { return }
    ctx.cg.fill(r)
}
public func NSFrameRect(_ r: CGRect) {
    guard let ctx = NSGraphicsContext.current() else { return }
    ctx.cg.stroke(r)
}

// ---- NSWindow / NSWindowController / NSMenu / NSEvent ----

@objc(NSEvent)
public class NSEvent: NSObject {
    public var typeName: String = "leftMouseDown"
    public var location: CGPoint = .zero
    public var keyCode: UInt16 = 0
    public var characters: String = ""
    public var modifierFlags: Int = 0
    public var clickCount: Int = 1
    public init(type: String, location: CGPoint = .zero) {
        self.typeName = type
        self.location = location
        super.init()
    }
    public func typeString() -> String { return typeName }
    public func locationInWindow() -> CGPoint { return location }
    public func keyCodeValue() -> UInt16 { return keyCode }
    public func charactersString() -> String { return characters }
    public func modifierFlagsValue() -> Int { return modifierFlags }
}

@objc(NSWindow)
public class NSWindow: NSResponder {
    public var frame: CGRect
    public var title: String = ""
    public var contentView: NSView
    public var isVisible: Bool = false
    public var isReleasedWhenClosed: Bool = true
    public var styleMask: Int = 0
    public var level: Int = 0
    public var backgroundColor: NSColor = NSColor.windowBackgroundColor
    public var isOpaque: Bool = true
    public var delegate: AnyObject? = nil
    public var screenFrame: CGRect = CGRect(x: 0, y: 0, width: 1920, height: 1080)

    
    public init(contentRect: CGRect, styleMask: Int, backing: Int, defer flag: Bool) {
        self.frame = contentRect
        self.styleMask = styleMask
        self.contentView = NSView(frame: CGRect(origin: .zero, size: contentRect.size))
        super.init()
        _ = backing; _ = flag
    }
    public func setTitle(_ t: String?) { title = t ?? "" }
    public func titleString() -> String { return title }
    public func setContentView(_ v: NSView) {
        v.superview = nil
        v.frame = CGRect(origin: .zero, size: frame.size)
        contentView = v
    }
    public func contentViewValue() -> NSView { return contentView }
    public func makeKeyAndOrderFront(_ sender: AnyObject?) { isVisible = true }
    public func orderFront(_ sender: AnyObject?) { isVisible = true }
    public func orderOut(_ sender: AnyObject?) { isVisible = false }
    public func close() {
        isVisible = false
        if let d = delegate { _ = _sendSelector(d, "windowWillClose:", self) }
    }
    public func setFrame(_ r: CGRect, display flag: Int32) { frame = r; _ = flag }
    public func setBackgroundColor(_ c: NSColor) { backgroundColor = c }
    public func center() {
        frame.origin = CGPoint(x: (screenFrame.size.width - frame.size.width) / 2,
                               y: (screenFrame.size.height - frame.size.height) / 2)
    }
    public func isVisibleValue() -> Int32 { return isVisible ? 1 : 0 }
    public func setDelegate(_ d: AnyObject?) { delegate = d }
    /// Headless snapshot: renders the content view hierarchy into a bitmap
    /// CGContext and returns the recording context.
    public func snapshot() -> CGContext {
        let ctx = CGContext(width: Int(frame.size.width), height: Int(frame.size.height))
        contentView.renderInto(ctx)
        return ctx
    }
}

@objc(NSWindowController)
public class NSWindowController: NSResponder {
    public var window: NSWindow? = nil
    public override init() { super.init() }
    
    public init(window: NSWindow?) {
        self.window = window
        super.init()
    }
    public func showWindow(_ sender: AnyObject?) { window?.makeKeyAndOrderFront(sender) }
    public func windowValue() -> NSWindow? { return window }
}

@objc(NSMenu)
public class NSMenu: NSObject {
    public var title: String = ""
    public var items: [NSMenuItem] = []
    public override init() { super.init() }
    
    public init(title: String) { self.title = title; super.init() }
    public func addItem(_ item: NSMenuItem) { items.append(item) }
    public func addItemWithTitle(_ title: String, action: String?, keyEquivalent: String) -> NSMenuItem {
        let it = NSMenuItem(title: title, action: action, keyEquivalent: keyEquivalent)
        items.append(it)
        return it
    }
    public func numberOfItems() -> Int { return items.count }
    public func itemAt(_ i: Int) -> NSMenuItem? { return i >= 0 && i < items.count ? items[i] : nil }
}

@objc(NSMenuItem)
public class NSMenuItem: NSObject {
    public var title: String = ""
    public var action: String? = nil
    public var keyEquivalent: String = ""
    public var submenu: NSMenu? = nil
    public var target: AnyObject? = nil
    public override init() { super.init() }
    
    public init(title: String, action: String?, keyEquivalent: String) {
        self.title = title; self.action = action; self.keyEquivalent = keyEquivalent
        super.init()
    }
    public func setSubmenu(_ m: NSMenu) { submenu = m }
}

@objc(NSAlert)
public class NSAlert: NSObject {
    public var messageText: String = ""
    public var informativeText: String = ""
    public var buttons: [String] = []
    public override init() { super.init() }
    public func setMessageText(_ s: String) { messageText = s }
    public func setInformativeText(_ s: String) { informativeText = s }
    public func addButtonWithTitle(_ s: String) -> NSButton {
        buttons.append(s)
        return NSButton.buttonWithTitle(s, target: nil, action: nil)
    }
    public func runModal() -> Int { return 1 }
    public func messageTextString() -> String { return messageText }
    public func buttonCount() -> Int { return buttons.count }
}

// ---- objc selector helper (internal) ----

@_silgen_name("dw_objc_msg1")
func dw_objc_msg1(_ obj: UnsafeRawPointer?, _ sel: UnsafePointer<CChar>?, _ a0: UnsafeRawPointer?) -> UnsafeRawPointer?

func _sendSelector(_ target: AnyObject, _ name: String, _ arg: AnyObject? = nil) -> UnsafeRawPointer? {
    let raw = UnsafeRawPointer(Unmanaged.passUnretained(target).toOpaque())
    let sel = name + "\0"
    let a = arg.map { UnsafeRawPointer(Unmanaged.passUnretained($0).toOpaque()) }
    return sel.withCString { p in dw_objc_msg1(raw, p, a) }
}
