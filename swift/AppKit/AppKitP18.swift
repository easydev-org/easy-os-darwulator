@_exported import Foundation
@_exported import CoreGraphics
@_exported import QuartzCore

// =====================================================================
// P18 — AppKit completeness: NSViewController, table/outline/collection
// views, Auto Layout v2 (priorities + intrinsic sizes + layout guides),
// pasteboard, panels, status bar, toolbar, undo manager, tracking areas,
// bitmap image reps, text editing, window sheets/fullscreen.
// =====================================================================

// ---- NSEdgeInsets / helpers ---------------------------------------------

public struct NSEdgeInsets: Equatable {
    public var top: CGFloat, left: CGFloat, bottom: CGFloat, right: CGFloat
    public var leading: CGFloat { get { left } set { left = newValue } }
    public var trailing: CGFloat { get { right } set { right = newValue } }
    public init(top: CGFloat = 0, left: CGFloat = 0, bottom: CGFloat = 0, right: CGFloat = 0) {
        self.top = top; self.left = left; self.bottom = bottom; self.right = right
    }
    public static let zero = NSEdgeInsets()
}

// =====================================================================
// NSPasteboard
// =====================================================================

public typealias NSPasteboardType = NSPasteboard.PasteboardType

@objc(NSPasteboard)
open class NSPasteboard: NSObject {
    public struct PasteboardType: RawRepresentable, Hashable {
        public var rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public init(_ raw: String) { self.rawValue = raw }
        public static let string = PasteboardType("public.utf8-plain-text")
        public static let rtf = PasteboardType("public.rtf")
        public static let html = PasteboardType("public.html")
        public static let png = PasteboardType("public.png")
        public static let tiff = PasteboardType("public.tiff")
        public static let fileURL = PasteboardType("public.file-url")
        public static let URL = PasteboardType("public.url")
        public static let color = PasteboardType("com.apple.cocoa.pasteboard.color")
        public static let multipleTextSelection = PasteboardType("com.apple.cocoa.pasteboard.multiple-text-selection")
        public static let findPanelSearchOptions = PasteboardType("com.apple.cocoa.pasteboard.find-panel-search-options")
    }
    public static let general = NSPasteboard(name: "Apple CFPasteboard general")
    public static let drag = NSPasteboard(name: "Apple CFPasteboard drag")
    public static let find = NSPasteboard(name: "Apple CFPasteboard find")
    public static let font = NSPasteboard(name: "Apple CFPasteboard font")
    public static let ruler = NSPasteboard(name: "Apple CFPasteboard ruler")
    private static var _registry: [String: NSPasteboard] = [:]
    private static var _changeCount = 0

    public let name: String
    public var changeCount: Int = 0
    public var types: [NSPasteboardType] = []
    var _items: [[NSPasteboardType: NSObject]] = []

    public override init() { self.name = "default"; super.init() }

    public init(name: String) {
        self.name = name
        super.init()
    }
    public class func pasteboardWithName(_ name: String) -> NSPasteboard {
        if let p = _registry[name] { return p }
        let p = NSPasteboard(name: name)
        _registry[name] = p
        return p
    }
    public class func pasteboardWithUniqueName() -> NSPasteboard {
        _changeCount += 1
        return pasteboardWithName("unique-\(_changeCount)")
    }
    public func releaseGlobally() {}

    @discardableResult
    public func clearContents() -> Int {
        _items = []
        types = []
        NSPasteboard._changeCount += 1
        changeCount = NSPasteboard._changeCount
        if name == "Apple CFPasteboard general" { _ = _wsClipboardClear() }
        return changeCount
    }
    @discardableResult
    public func declareTypes(_ newTypes: [NSPasteboardType], owner: AnyObject?) -> Int {
        types = newTypes
        _items = [Dictionary<NSPasteboardType, NSObject>()]
        NSPasteboard._changeCount += 1
        changeCount = NSPasteboard._changeCount
        return changeCount
    }
    public func addTypes(_ newTypes: [NSPasteboardType], owner: AnyObject?) -> Int {
        for t in newTypes where !types.contains(t) { types.append(t) }
        return changeCount
    }

    private func ensureItem(_ index: Int) {
        while _items.count <= index { _items.append([:]) }
    }
    @discardableResult
    public func setString(_ string: String, forType dataType: NSPasteboardType) -> Bool {
        ensureItem(0)
        _items[0][dataType] = NSString(utf8String: string)
        if !types.contains(dataType) { types.append(dataType) }
        NSPasteboard._changeCount += 1
        changeCount = NSPasteboard._changeCount
        if name == "Apple CFPasteboard general" { _wsPublish() }
        return true
    }
    public func string(forType dataType: NSPasteboardType) -> String? {
        guard let obj = _items.first?[dataType] as? NSString else { return nil }
        return String(cString: obj.utf8String!)
    }
    @discardableResult
    public func setData(_ data: Data, forType dataType: NSPasteboardType) -> Bool {
        ensureItem(0)
        _items[0][dataType] = data.ns
        if !types.contains(dataType) { types.append(dataType) }
        NSPasteboard._changeCount += 1
        changeCount = NSPasteboard._changeCount
        if name == "Apple CFPasteboard general" { _wsPublish() }
        return true
    }
    public func data(forType dataType: NSPasteboardType) -> Data? {
        guard let obj = _items.first?[dataType] as? NSData else { return nil }
        return Data(obj)
    }
    @discardableResult
    public func setPropertyList(_ plist: Any, forType dataType: NSPasteboardType) -> Bool {
        ensureItem(0)
        if let s = plist as? String { _items[0][dataType] = NSString(utf8String: s); return true }
        return false
    }
    public func propertyList(forType dataType: NSPasteboardType) -> Any? {
        return string(forType: dataType)
    }
    public func writeObjects(_ objects: [AnyObject]) -> Bool {
        clearContents()
        for o in objects {
            if let s = o as? String {
                _ = setString(s, forType: .string)
            } else if let s = o as? NSString {
                _ = setString(String(cString: s.utf8String!), forType: .string)
            } else if let u = o as? NSURL {
                if let us = u.absoluteStringCString() {
                    _ = setString(String(cString: us), forType: .URL)
                }
            }
        }
        return true
    }
    public func readObjects(forClasses classes: [AnyClass], options: [String: Any]? = nil) -> [Any]? {
        var out: [Any] = []
        if let s = string(forType: .string) { out.append(s) }
        if let u = string(forType: .URL) { out.append(u) }
        return out
    }
    public func canReadObject(forClasses classes: [AnyClass], options: [String: Any]? = nil) -> Bool {
        return !_items.isEmpty && !_items[0].isEmpty
    }
    public func numberOfItems() -> Int { return _items.count }
    public func pasteboardItems() -> [NSPasteboardItem]? {
        return _items.map { dict in
            let item = NSPasteboardItem()
            for (k, v) in dict { item._values[k] = v }
            return item
        }
    }
}

@objc(NSPasteboardItem)
open class NSPasteboardItem: NSObject {
    var _values: [NSPasteboardType: NSObject] = [:]
    public override init() { super.init() }
    public var types: [NSPasteboardType] { return Array(_values.keys) }
    public func setString(_ string: String, forType type: NSPasteboardType) -> Bool {
        _values[type] = NSString(utf8String: string)
        return true
    }
    public func string(forType type: NSPasteboardType) -> String? {
        guard let obj = _values[type] as? NSString else { return nil }
        return String(cString: obj.utf8String!)
    }
    public func setData(_ data: Data, forType type: NSPasteboardType) -> Bool {
        _values[type] = data.ns
        return true
    }
    public func data(forType type: NSPasteboardType) -> Data? {
        guard let obj = _values[type] as? NSData else { return nil }
        return Data(obj)
    }
}

public protocol NSPasteboardWriting {}
public protocol NSPasteboardReading {}

// =====================================================================
// NSUndoManager
// =====================================================================

@objc(NSUndoManager)
open class NSUndoManager: NSObject {
    public struct Registration {
        public var target: AnyObject
        public var selector: String
        public var object: AnyObject?
    }
    public var undoStack: [[Registration]] = []
    public var redoStack: [[Registration]] = []
    public var groupsByEvent: Bool = true
    public var levelsOfUndo: Int = 0
    public var undoActionName: String = ""
    public var redoActionName: String = ""
    public var isUndoing: Bool = false
    public var isRedoing: Bool = false
    public var isUndoRegistrationEnabled: Bool = true
    private var _group: [Registration] = []
    private var _groupDepth: Int = 0
    private var _groupName: String = ""
    public var canUndo: Bool { return !undoStack.isEmpty }
    public var canRedo: Bool { return !redoStack.isEmpty }
    public var undoCount: Int { return undoStack.count }
    public var redoCount: Int { return redoStack.count }

    public override init() { super.init() }

    public func beginUndoGrouping() {
        _groupDepth += 1
    }
    public func endUndoGrouping() {
        if _groupDepth > 0 { _groupDepth -= 1 }
        if _groupDepth == 0 && !_group.isEmpty {
            undoStack.append(_group)
            redoStack.removeAll()
            undoActionName = _groupName.isEmpty ? "Undo" : _groupName
            _group = []
            _groupName = ""
            if levelsOfUndo > 0 && undoStack.count > levelsOfUndo {
                undoStack.removeFirst(undoStack.count - levelsOfUndo)
            }
        }
    }
    public func setActionName(_ name: String) {
        _groupName = name
        undoActionName = name
    }
    public func registerUndo(withTarget target: AnyObject, selector: String, object: AnyObject?) {
        if !isUndoRegistrationEnabled { return }
        let reg = Registration(target: target, selector: selector, object: object)
        if _groupDepth == 0 {
            _group.append(reg)
            _groupDepth = 1
            endUndoGrouping()
        } else {
            _group.append(reg)
        }
    }
    public func undo() {
        guard let group = undoStack.popLast() else { return }
        isUndoing = true
        redoStack.append(group)
        for reg in group.reversed() {
            _ = _safeSendSelector(reg.target, reg.selector, reg.object)
        }
        isUndoing = false
        undoActionName = ""
    }
    public func redo() {
        guard let group = redoStack.popLast() else { return }
        isRedoing = true
        undoStack.append(group)
        for reg in group {
            _ = _safeSendSelector(reg.target, reg.selector, reg.object)
        }
        isRedoing = false
        redoActionName = ""
    }
    public func removeAllActions() {
        undoStack.removeAll(); redoStack.removeAll(); _group.removeAll()
    }
    public func removeAllActions(withTarget target: AnyObject) {
        let t = target as AnyObject
        func filt(_ g: [Registration]) -> [Registration] { return g.filter { $0.target !== t } }
        undoStack = undoStack.map(filt).filter { !$0.isEmpty }
        redoStack = redoStack.map(filt).filter { !$0.isEmpty }
    }
    public func groupingLevel() -> Int { return _groupDepth }
    public func disableUndoRegistration() { isUndoRegistrationEnabled = false }
    public func enableUndoRegistration() { isUndoRegistrationEnabled = true }
}

// =====================================================================
// NSTrackingArea
// =====================================================================

public typealias NSTrackingAreaOptions = NSTrackingArea.Options


@objc(NSTrackingArea)
open class NSTrackingArea: NSObject {
    public var rect: CGRect
    public var options: NSTrackingArea.Options
    public var owner: AnyObject?
    public var userInfo: [AnyHashable: Any]?
    public init(rect: CGRect, options: NSTrackingArea.Options, owner: AnyObject?, userInfo: [AnyHashable: Any]?) {
        self.rect = rect
        self.options = options
        self.owner = owner
        self.userInfo = userInfo
        super.init()
    }
}

// =====================================================================
// NSImageRep / NSBitmapImageRep / NSGraphicsContext bitmap
// =====================================================================

@objc(NSImageRep)
open class NSImageRep: NSObject {
    public var pixelsWide: Int = 0
    public var pixelsHigh: Int = 0
    public var size: CGSize = .zero
    public var bitsPerSample: Int = 8
    public var samplesPerPixel: Int = 4
    public var hasAlpha: Bool = true
    public var isPlanar: Bool = false
    public var colorSpaceName: String = "NSCalibratedRGBColorSpace"
    public var bytesPerRow: Int = 0
    public override init() { super.init() }
    public init?(coder: NSCoder) { super.init() }
    open func draw(in rect: CGRect) -> Bool { return true }
    open func draw(at point: CGPoint) -> Bool { return true }
    open func draw() -> Bool { return true }
}

@objc(NSBitmapImageRep)
open class NSBitmapImageRep: NSImageRep {
    public var bitmapData: Data
    public var samplesPerPixelValue: Int
    public var isFlipped: Bool = false
    public init(bitmapDataPlanes planes: [UnsafeMutablePointer<UInt8>?]?, pixelsWide width: Int, pixelsHigh height: Int,
                bitsPerSample bps: Int, samplesPerPixel spp: Int, hasAlpha: Bool, isPlanar: Bool,
                colorSpaceName: String, bytesPerRow rowBytes: Int, bitsPerPixel bpp: Int) {
        self.bitmapData = Data(count: max(1, rowBytes * height))
        self.samplesPerPixelValue = spp
        super.init()
        self.pixelsWide = width
        self.pixelsHigh = height
        self.size = CGSize(width: CGFloat(width), height: CGFloat(height))
        self.bitsPerSample = bps
        self.samplesPerPixel = spp
        self.hasAlpha = hasAlpha
        self.isPlanar = isPlanar
        self.colorSpaceName = colorSpaceName
        self.bytesPerRow = rowBytes
        if let planes, let p0 = planes.first {
            var bytes = [UInt8](repeating: 0, count: rowBytes * height)
            for i in 0..<(rowBytes * height) { bytes[i] = p0![i] }
            self.bitmapData = Data(bytes)
        }
    }
    public convenience init?(data: Data) {
        // Decode PNG via NSImage (writes to a temp file, then reads with the
        // NSImage PNG reader), TIFF via the built-in TIFF reader, or treat the
        // bytes as raw RGBA if sized.
        let bytes = data.bytes
        if bytes.count >= 8 && ((bytes[0] == 0x49 && bytes[1] == 0x49 && bytes[2] == 0x2A && bytes[3] == 0x00) ||
                                (bytes[0] == 0x4D && bytes[1] == 0x4D && bytes[2] == 0x00 && bytes[3] == 0x2A)) {
            if let t = _p18TIFFDecode(bytes) {
                self.init(bitmapDataPlanes: nil, pixelsWide: t.w, pixelsHigh: t.h, bitsPerSample: 8,
                          samplesPerPixel: t.samples, hasAlpha: t.samples == 4, isPlanar: false,
                          colorSpaceName: "NSCalibratedRGBColorSpace", bytesPerRow: t.w * t.samples, bitsPerPixel: t.samples * 8)
                self.bitmapData = Data(t.rgba)
                return
            }
        }
        var img: NSImage? = nil
        if bytes.count >= 8 && bytes[0] == 0x89 && bytes[1] == 0x50 {
            let tmp = "/tmp/dw_p18_rep_\(bytes.count).png"
            _ = (data.ns).writeToFile(tmp)
            img = NSImage(contentsOfFile: tmp)
        }
        if let cg = img?.cgImage, !cg.pixels.isEmpty {
            let w = cg.width, h = cg.height
            self.init(bitmapDataPlanes: nil, pixelsWide: w, pixelsHigh: h, bitsPerSample: 8,
                      samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                      colorSpaceName: "NSCalibratedRGBColorSpace", bytesPerRow: w * 4, bitsPerPixel: 32)
            self.bitmapData = Data(cg.pixels)
            return
        }
        // Raw RGBA (square root of byte count / 4)
        let pixels = bytes.count / 4
        let side = Int(Double(pixels).squareRoot())
        if side > 0 && side * side == pixels {
            self.init(bitmapDataPlanes: nil, pixelsWide: side, pixelsHigh: side, bitsPerSample: 8,
                      samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                      colorSpaceName: "NSCalibratedRGBColorSpace", bytesPerRow: side * 4, bitsPerPixel: 32)
            self.bitmapData = data
            return
        }
        return nil
    }
    public func colorAt(x: Int, y: Int) -> NSColor? {
        let bytes = bitmapData.bytes
        let bpp = max(1, bytes.count / max(1, pixelsWide * pixelsHigh))
        let i = (y * pixelsWide + x) * bpp
        if i + 2 >= bytes.count { return nil }
        if bpp >= 4 {
            return NSColor(cg: CGColor(red: CGFloat(bytes[i]) / 255.0, green: CGFloat(bytes[i + 1]) / 255.0,
                                       blue: CGFloat(bytes[i + 2]) / 255.0, alpha: CGFloat(bytes[i + 3]) / 255.0))
        }
        return NSColor(cg: CGColor(gray: CGFloat(bytes[i]) / 255.0, alpha: 1))
    }
    public func setColor(_ color: NSColor, atX x: Int, y: Int) {
        var bytes = bitmapData.bytes
        let bpp = max(1, bytes.count / max(1, pixelsWide * pixelsHigh))
        let i = (y * pixelsWide + x) * bpp
        if i + 2 >= bytes.count { return }
        let c = color.cgColorValue.components
        if bpp >= 4 {
            let r = c.count >= 4 ? c[0] : (c.count == 2 ? c[0] : 0)
            let g = c.count >= 4 ? c[1] : (c.count == 2 ? c[0] : 0)
            let b = c.count >= 4 ? c[2] : (c.count == 2 ? c[0] : 0)
            let a = c.count >= 4 ? c[3] : (c.count == 2 ? c[1] : 1)
            bytes[i] = UInt8(max(0, min(255, Int(r * 255))))
            bytes[i + 1] = UInt8(max(0, min(255, Int(g * 255))))
            bytes[i + 2] = UInt8(max(0, min(255, Int(b * 255))))
            bytes[i + 3] = UInt8(max(0, min(255, Int(a * 255))))
        }
        bitmapData = Data(bytes)
    }
    /// Encode as PNG (uncompressed stored deflate, CRC32 + Adler32).
    public func representation(using storageType: Int, properties: [String: Any] = [:]) -> Data? {
        let bytes = bitmapData.bytes
        if pixelsWide <= 0 || pixelsHigh <= 0 { return nil }
        // NSBitmapImageRep.FileType: 0 tiff, 1 bmp, 2 gif, 3 jpeg, 4 png, 5 jpeg2000
        switch storageType {
        case 0:
            return tiffRepresentation
        case 3:
            return _p18JPEGEncode(bytes, pixelsWide, pixelsHigh)
        default:
            let raw = _p18PNGEncode(bytes, pixelsWide, pixelsHigh, channels: samplesPerPixelValue)
            return Data(raw)
        }
    }
    /// TIFF (uncompressed, little-endian `II`, RGBA or RGB strip).
    public var tiffRepresentation: Data? {
        let bytes = bitmapData.bytes
        let w = pixelsWide, h = pixelsHigh
        if w <= 0 || h <= 0 { return nil }
        return Data(_p18TIFFEncode(bytes, w, h, samples: samplesPerPixelValue))
    }
    public func setProperty(_ property: Int, withValue value: Any?) -> Bool { return false }
}

// Minimal PNG encoder (stored deflate blocks) shared by NSBitmapImageRep.
public func _p18CRC32(_ data: [UInt8]) -> UInt32 {
    var c: UInt32 = 0xFFFF_FFFF
    for b in data {
        c ^= UInt32(b)
        var k = 0
        while k < 8 { c = (c & 1) != 0 ? (c >> 1) ^ 0xEDB8_8320 : c >> 1; k += 1 }
    }
    return c ^ 0xFFFF_FFFF
}
public func _p18Adler32(_ data: [UInt8]) -> UInt32 {
    var a: UInt32 = 1, b: UInt32 = 0
    for x in data { a = (a + UInt32(x)) % 65521; b = (b + a) % 65521 }
    return (b << 16) | a
}
private func _p18BE32(_ v: UInt32) -> [UInt8] { return [UInt8((v >> 24) & 255), UInt8((v >> 16) & 255), UInt8((v >> 8) & 255), UInt8(v & 255)] }
private func _p18Chunk(_ type: String, _ body: [UInt8]) -> [UInt8] {
    var out: [UInt8] = _p18BE32(UInt32(body.count))
    let t = Array(type.utf8)
    out.append(contentsOf: t)
    out.append(contentsOf: body)
    var crcIn: [UInt8] = t
    crcIn.append(contentsOf: body)
    out.append(contentsOf: _p18BE32(_p18CRC32(crcIn)))
    return out
}
public func _p18PNGEncode(_ rgba: [UInt8], _ w: Int, _ h: Int, channels: Int = 4) -> [UInt8] {
    let ch = channels == 4 ? 4 : 4
    var raw: [UInt8] = []
    raw.reserveCapacity((w * ch + 1) * h)
    for y in 0..<h {
        raw.append(0) // filter none
        let row = y * w * 4
        for x in 0..<w {
            let i = row + x * 4
            if i + 3 < rgba.count {
                raw.append(rgba[i]); raw.append(rgba[i + 1]); raw.append(rgba[i + 2]); raw.append(rgba[i + 3])
            } else { raw.append(0); raw.append(0); raw.append(0); raw.append(255) }
        }
    }
    var z: [UInt8] = [0x78, 0x01]
    var off = 0
    while off < raw.count {
        let n = min(65535, raw.count - off)
        let last: UInt8 = off + n >= raw.count ? 1 : 0
        z.append(last)
        z.append(UInt8(n & 255)); z.append(UInt8((n >> 8) & 255))
        let inv = ~n
        z.append(UInt8(inv & 255)); z.append(UInt8((inv >> 8) & 255))
        z.append(contentsOf: raw[off..<(off + n)])
        off += n
    }
    z.append(contentsOf: _p18BE32(_p18Adler32(raw)))
    var out: [UInt8] = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]
    var ihdr: [UInt8] = _p18BE32(UInt32(w)) + _p18BE32(UInt32(h))
    ihdr += [8, 6, 0, 0, 0] // 8-bit RGBA
    out.append(contentsOf: _p18Chunk("IHDR", ihdr))
    out.append(contentsOf: _p18Chunk("IDAT", z))
    out.append(contentsOf: _p18Chunk("IEND", []))
    return out
}

// NSGraphicsContext bitmap context convenience
extension NSGraphicsContext {
    public convenience init?(bitmapImageRep rep: NSBitmapImageRep?) {
        guard let rep else { return nil }
        self.init(cg: CGContext(width: rep.pixelsWide, height: rep.pixelsHigh))
    }
}

// =====================================================================
// Auto Layout v2: priorities, intrinsic content size, layout guides
// =====================================================================

@objc(NSLayoutGuide)
open class NSLayoutGuide: NSView {
    public weak var owningView: NSView?
    public override init() { super.init() }
    public init(owner: NSView) {
        self.owningView = owner
        super.init()
    }
    public func _attach(to view: NSView) {
        self.superview = view
    }
}

public enum NSLayoutPriority {
    public static let required: Float = 1000
    public static let defaultHigh: Float = 750
    public static let dragThatCanResizeWindow: Float = 510
    public static let windowSizeStayPut: Float = 500
    public static let defaultLow: Float = 250
    public static let fittingSizeCompression: Float = 50
}

extension NSView {
    public var leadingAnchorGuide: NSLayoutXAxisAnchor { return NSLayoutXAxisAnchor(view: self, attribute: .leading) }
    public var trailingAnchorGuide: NSLayoutXAxisAnchor { return NSLayoutXAxisAnchor(view: self, attribute: .trailing) }
    public var leftAnchorGuide: NSLayoutXAxisAnchor { return NSLayoutXAxisAnchor(view: self, attribute: .left) }
    public var rightAnchorGuide: NSLayoutXAxisAnchor { return NSLayoutXAxisAnchor(view: self, attribute: .right) }
    public var centerXAnchorGuide: NSLayoutXAxisAnchor { return NSLayoutXAxisAnchor(view: self, attribute: .centerX) }
    public var topAnchorGuide: NSLayoutYAxisAnchor { return NSLayoutYAxisAnchor(view: self, attribute: .top) }
    public var bottomAnchorGuide: NSLayoutYAxisAnchor { return NSLayoutYAxisAnchor(view: self, attribute: .bottom) }
    public var centerYAnchorGuide: NSLayoutYAxisAnchor { return NSLayoutYAxisAnchor(view: self, attribute: .centerY) }

    /// Intrinsic content size for standard controls, used by Auto Layout when
    /// no explicit width/height constraints are present.
    public func _p18IntrinsicSize() -> CGSize {
        let s = intrinsicContentSize
        if s.width >= 0 && s.height >= 0 { return s }
        if let tf = self as? NSTextField {
            let f = tf.font ?? NSFont.systemFontOfSize(13)
            let w = CGTextWidth(tf.stringValue.isEmpty ? tf.placeholder : tf.stringValue, f.pointSize)
            return CGSize(width: w + (tf.isBezeled ? 12 : 0), height: f.lineHeight)
        }
        if let b = self as? NSButton {
            let f = b.font ?? NSFont.systemFontOfSize(13)
            return CGSize(width: CGTextWidth(b.title, f.pointSize) + 20, height: max(20, f.lineHeight + 6))
        }
        if let sv = self as? NSStackView {
            return sv._p18StackIntrinsicSize()
        }
        if let _ = self as? NSImageView { return CGSize(width: 24, height: 24) }
        return CGSize(width: 0, height: 0)
    }

    /// Solve Auto Layout constraints for this view's subtree (called from
    /// `layoutSubtreeIfNeeded`), honoring priorities and intrinsic sizes.
    public func _p18SolveLayout() {
        var all: [NSLayoutConstraint] = []
        _p18Collect(&all)
        if all.isEmpty {
            _p18ApplyIntrinsicSizes()
            return
        }
        _p18ApplyIntrinsicSizes()
        // Sort by descending priority so required constraints dominate.
        let sorted = all.sorted { $0.priority.rawValue > $1.priority.rawValue }
        let guides = _p18Guides()
        for _ in 0..<120 {
            var moved = false
            for c in sorted {
                guard let v1 = c.firstItem as? NSView else { continue }
                let v2 = c.secondItem as? NSView
                let anc = v1._p18CommonAncestor(v2)
                let cur = NSView._p18AttrValue(v1, c.firstAttribute, in: anc)
                var target: CGFloat
                if let v2, c.secondAttribute != .notAnAttribute {
                    target = NSView._p18AttrValue(v2, c.secondAttribute, in: anc) * c.multiplier + c.constant
                } else {
                    target = c.constant
                }
                let diff = target - cur
                if abs(diff) < 0.001 { continue }
                switch c.relation {
                case .equal: break
                case .greaterThanOrEqual: if diff <= 0 { continue }
                case .lessThanOrEqual: if diff >= 0 { continue }
                }
                if !guides.contains(where: { $0 === v1 }) && v1.superview == nil && v1 !== self { continue }
                NSView._p18Apply(v1, c.firstAttribute, diff)
                moved = true
            }
            if !moved { break }
        }
    }

    private func _p18ApplyIntrinsicSizes() {
        let explicitW = _p18HasExplicit(.width)
        let explicitH = _p18HasExplicit(.height)
        if !explicitW || !explicitH {
            let s = _p18IntrinsicSize()
            if !explicitW && s.width > 0 { frame.size.width = s.width }
            if !explicitH && s.height > 0 { frame.size.height = s.height }
        }
        for v in subviews { v._p18ApplyIntrinsicSizes() }
    }

    private func _p18HasExplicit(_ attr: NSLayoutConstraint.Attribute) -> Bool {
        for c in constraints where c.isActive {
            if c.firstAttribute == attr && (c.secondItem == nil || c.secondAttribute == .notAnAttribute) { return true }
        }
        for c in NSLayoutConstraint._activeConstraints where c.isActive {
            if c.firstItem as? NSView === self && c.firstAttribute == attr && (c.secondItem == nil || c.secondAttribute == .notAnAttribute) { return true }
        }
        return false
    }

    private func _p18Guides() -> [NSView] { return [] }

    private func _p18Collect(_ out: inout [NSLayoutConstraint]) {
        for c in constraints where c.isActive { if !out.contains(where: { $0 === c }) { out.append(c) } }
        for c in NSLayoutConstraint._activeConstraints where c.isActive {
            let v1 = c.firstItem as? NSView
            let v2 = c.secondItem as? NSView
            if (v1?.isDescendant(of: self) ?? false) || (v2?.isDescendant(of: self) ?? false) {
                if !out.contains(where: { $0 === c }) { out.append(c) }
            }
        }
        for v in subviews { v._p18Collect(&out) }
    }

    private func _p18CommonAncestor(_ other: NSView?) -> NSView {
        guard let other else { return self }
        var chain: [NSView] = []
        var v: NSView? = self
        while let cur = v { chain.append(cur); v = cur.superview }
        var o: NSView? = other
        while let cur = o {
            if chain.contains(where: { $0 === cur }) { return cur }
            o = cur.superview
        }
        return self
    }

    private func _p18FrameInAncestor(_ ancestor: NSView) -> CGRect {
        if self === ancestor { return frame }
        if let s = superview {
            let pf = s._p18FrameInAncestor(ancestor)
            return CGRect(x: pf.minX + frame.minX, y: pf.minY + frame.minY, width: frame.size.width, height: frame.size.height)
        }
        return frame
    }

    private static func _p18AttrValue(_ view: NSView, _ attr: NSLayoutConstraint.Attribute, in anc: NSView) -> CGFloat {
        let f = view._p18FrameInAncestor(anc)
        switch attr {
        case .left, .leading: return f.minX
        case .right, .trailing: return f.maxX
        case .top: return f.minY
        case .bottom: return f.maxY
        case .width: return f.size.width
        case .height: return f.size.height
        case .centerX: return f.midX
        case .centerY: return f.midY
        case .firstBaseline, .lastBaseline: return f.minY + f.size.height * 0.8
        case .notAnAttribute: return 0
        }
    }

    private static func _p18Apply(_ view: NSView, _ attr: NSLayoutConstraint.Attribute, _ diff: CGFloat) {
        switch attr {
        case .width: view.frame.size.width = max(0, view.frame.size.width + diff)
        case .height: view.frame.size.height = max(0, view.frame.size.height + diff)
        case .centerX, .right, .trailing: view.frame.origin.x += diff
        case .centerY, .bottom: view.frame.origin.y += diff
        case .top: view.frame.origin.y += diff
        default: view.frame.origin.x += diff
        }
    }

    /// Compute the fitting size from constraints + intrinsic sizes.
    public func _p18FittingSize() -> CGSize {
        let saved = subviews.map { $0.frame }
        let savedSelf = frame
        _p18SolveLayout()
        var maxX: CGFloat = 0, maxY: CGFloat = 0
        for v in subviews {
            maxX = max(maxX, v.frame.maxX)
            maxY = max(maxY, v.frame.maxY)
        }
        let result = CGSize(width: maxX, height: maxY)
        for (i, v) in subviews.enumerated() { v.frame = saved[i] }
        frame = savedSelf
        return result
    }
}

public class NSLayoutXAxisAnchor: NSLayoutAnchor<NSLayoutXAxisAnchor> {
    public func constraint(equalTo anchor: NSLayoutXAxisAnchor) -> NSLayoutConstraint {
        return NSLayoutConstraint(item: view as Any, attribute: attribute, relatedBy: .equal, toItem: anchor.view, attribute: anchor.attribute, multiplier: 1, constant: 0)
    }
    public func constraint(equalTo anchor: NSLayoutXAxisAnchor, constant c: CGFloat) -> NSLayoutConstraint {
        return NSLayoutConstraint(item: view as Any, attribute: attribute, relatedBy: .equal, toItem: anchor.view, attribute: anchor.attribute, multiplier: 1, constant: c)
    }
    public func constraint(greaterThanOrEqualTo anchor: NSLayoutXAxisAnchor) -> NSLayoutConstraint {
        return NSLayoutConstraint(item: view as Any, attribute: attribute, relatedBy: .greaterThanOrEqual, toItem: anchor.view, attribute: anchor.attribute, multiplier: 1, constant: 0)
    }
    public func constraint(greaterThanOrEqualTo anchor: NSLayoutXAxisAnchor, constant c: CGFloat) -> NSLayoutConstraint {
        return NSLayoutConstraint(item: view as Any, attribute: attribute, relatedBy: .greaterThanOrEqual, toItem: anchor.view, attribute: anchor.attribute, multiplier: 1, constant: c)
    }
    public func constraint(lessThanOrEqualTo anchor: NSLayoutXAxisAnchor) -> NSLayoutConstraint {
        return NSLayoutConstraint(item: view as Any, attribute: attribute, relatedBy: .lessThanOrEqual, toItem: anchor.view, attribute: anchor.attribute, multiplier: 1, constant: 0)
    }
    public func constraint(lessThanOrEqualTo anchor: NSLayoutXAxisAnchor, constant c: CGFloat) -> NSLayoutConstraint {
        return NSLayoutConstraint(item: view as Any, attribute: attribute, relatedBy: .lessThanOrEqual, toItem: anchor.view, attribute: anchor.attribute, multiplier: 1, constant: c)
    }
}
public class NSLayoutYAxisAnchor: NSLayoutAnchor<NSLayoutYAxisAnchor> {
    public func constraint(equalTo anchor: NSLayoutYAxisAnchor) -> NSLayoutConstraint {
        return NSLayoutConstraint(item: view as Any, attribute: attribute, relatedBy: .equal, toItem: anchor.view, attribute: anchor.attribute, multiplier: 1, constant: 0)
    }
    public func constraint(equalTo anchor: NSLayoutYAxisAnchor, constant c: CGFloat) -> NSLayoutConstraint {
        return NSLayoutConstraint(item: view as Any, attribute: attribute, relatedBy: .equal, toItem: anchor.view, attribute: anchor.attribute, multiplier: 1, constant: c)
    }
    public func constraint(greaterThanOrEqualTo anchor: NSLayoutYAxisAnchor) -> NSLayoutConstraint {
        return NSLayoutConstraint(item: view as Any, attribute: attribute, relatedBy: .greaterThanOrEqual, toItem: anchor.view, attribute: anchor.attribute, multiplier: 1, constant: 0)
    }
    public func constraint(greaterThanOrEqualTo anchor: NSLayoutYAxisAnchor, constant c: CGFloat) -> NSLayoutConstraint {
        return NSLayoutConstraint(item: view as Any, attribute: attribute, relatedBy: .greaterThanOrEqual, toItem: anchor.view, attribute: anchor.attribute, multiplier: 1, constant: c)
    }
    public func constraint(lessThanOrEqualTo anchor: NSLayoutYAxisAnchor) -> NSLayoutConstraint {
        return NSLayoutConstraint(item: view as Any, attribute: attribute, relatedBy: .lessThanOrEqual, toItem: anchor.view, attribute: anchor.attribute, multiplier: 1, constant: 0)
    }
    public func constraint(lessThanOrEqualTo anchor: NSLayoutYAxisAnchor, constant c: CGFloat) -> NSLayoutConstraint {
        return NSLayoutConstraint(item: view as Any, attribute: attribute, relatedBy: .lessThanOrEqual, toItem: anchor.view, attribute: anchor.attribute, multiplier: 1, constant: c)
    }
}

// =====================================================================
// NSViewController / NSWindowController additions
// =====================================================================

@objc(NSViewController)
open class NSViewController: NSResponder {
    public var view: NSView
    public var title: String? = ""
    public var representedObject: Any? = nil
    open var identifier: NSUserInterfaceItemIdentifier? = nil
    public var parent: NSViewController? = nil
    public var childViewControllers: [NSViewController] = []
    public var presentedViewControllers: [NSViewController]? = []
    open var preferredContentSize: NSSize = NSSize(width: 0, height: 0)
    public var isViewLoaded: Bool = true
    private var _viewLoadedOnce = false

    public override init() {
        self.view = NSView(frame: CGRect(x: 0, y: 0, width: 320, height: 240))
        super.init()
    }
    public init(nibName: String?, bundle: NSBundle?) {
        self.view = NSView(frame: CGRect(x: 0, y: 0, width: 320, height: 240))
        super.init()
    }
    public convenience init?(coder: AnyObject?) { self.init() }
    public override var nextResponder: NSResponder? {
        get { return view.nextResponder ?? super.nextResponder }
        set { }
    }
    open func loadView() {
        if view.frame.size.width == 0 { view.frame = CGRect(x: 0, y: 0, width: 320, height: 240) }
    }
    open func viewDidLoad() {}
    open func viewWillAppear() {}
    open func viewDidAppear() {}
    open func viewWillDisappear() {}
    open func viewDidDisappear() {}
    open func viewWillLayout() {}
    open func viewDidLayout() {}
    open func updateViewConstraints() {}

    public func loadViewIfNeeded() {
        if !_viewLoadedOnce {
            _viewLoadedOnce = true
            loadView()
            viewDidLoad()
        }
    }
    public func viewDidLoadOnce() {
        if !_viewLoadedOnce { _viewLoadedOnce = true; viewDidLoad() }
    }

    public func addChild(_ child: NSViewController) {
        child.parent = self
        if !childViewControllers.contains(where: { $0 === child }) { childViewControllers.append(child) }
        view.addSubview(child.view)
    }
    public func removeFromParent() {
        parent?.childViewControllers.removeAll { $0 === self }
        parent = nil
        view.removeFromSuperview()
    }

    /// Present `vc` as a sheet on the receiver's window.
    public func presentAsSheet(_ vc: NSViewController) {
        loadViewIfNeeded()
        vc.loadViewIfNeeded()
        vc.viewWillAppear()
        presentedViewControllers = [vc]
        vc.parent = self
        let host = self.view.window ?? NSApplication.sharedApplication().keyWindow
        if let w = host {
            w.beginSheet(vc.view, completionHandler: nil)
        } else {
            view.addSubview(vc.view)
        }
        vc.viewDidAppear()
    }
    public func presentAsModalWindow(_ vc: NSViewController) {
        loadViewIfNeeded()
        vc.loadViewIfNeeded()
        vc.viewWillAppear()
        presentedViewControllers = [vc]
        vc.parent = self
        let size = vc.preferredContentSize.width > 0 ? vc.preferredContentSize : CGSize(width: 400, height: 300)
        let w = NSWindow(contentRect: CGRect(origin: .zero, size: size), styleMask: 1, backing: 2, defer: false)
        w.title = vc.title ?? ""
        w.contentView = vc.view
        w.beginSheet(vc.view, completionHandler: nil)
        vc.viewDidAppear()
    }
    public func present(_ vc: NSViewController, animator: AnyObject? = nil, completion: (() -> Void)? = nil) {
        presentAsSheet(vc)
        completion?()
    }
    public func dismiss(_ sender: AnyObject?) {
        viewWillDisappear()
        if let w = view.window {
            w.endSheet(view.window ?? w)
        } else {
            view.removeFromSuperview()
        }
        for vc in presentedViewControllers ?? [] { vc.viewDidDisappear() }
        presentedViewControllers = []
        if let p = parent { p.presentedViewControllers?.removeAll { $0 === self } }
        viewDidDisappear()
    }
    open func dismiss(_ vc: NSViewController) {
        vc.dismiss(nil)
    }
}

@objc(NSSplitViewController)
open class NSSplitViewController: NSViewController {
    public var splitViewItems: [NSSplitViewItem] = []
    public var splitView: NSSplitView = NSSplitView()
    public override init() {
        super.init()
        self.view = splitView
    }
    public func addSplitViewItem(_ item: NSSplitViewItem) {
        splitViewItems.append(item)
        if let vc = item.viewController {
            addChild(vc)
            splitView.addArrangedSubview(vc.view)
            vc.view.frame = CGRect(x: 0, y: 0, width: item.minimumThickness, height: view.frame.size.height)
        }
    }
    public func removeSplitViewItem(_ item: NSSplitViewItem) {
        splitViewItems.removeAll { $0 === item }
        if let vc = item.viewController { vc.removeFromParent() }
    }
    open override func viewDidLayout() {
        splitView.layout()
    }
}

@objc(NSSplitViewItem)
open class NSSplitViewItem: NSObject {
    public var viewController: NSViewController?
    public var minimumThickness: CGFloat = 100
    public var maximumThickness: CGFloat = 10000
    public var isCollapsed: Bool = false
    public var canCollapse: Bool = true
    public var holdingPriority: NSLayoutConstraint.Priority = .defaultLow
    public override init() { super.init() }
    public class func sidebarWithViewController(_ vc: NSViewController) -> NSSplitViewItem {
        let i = NSSplitViewItem()
        i.viewController = vc
        i.minimumThickness = 150
        return i
    }
    public class func contentListWithViewController(_ vc: NSViewController) -> NSSplitViewItem {
        let i = NSSplitViewItem()
        i.viewController = vc
        return i
    }
    public class func splitViewItem(withViewController vc: NSViewController) -> NSSplitViewItem {
        let i = NSSplitViewItem()
        i.viewController = vc
        return i
    }
}

@objc(NSSplitView)
open class NSSplitView: NSView {
    public var isVertical: Bool = true
    public var dividerStyle: Int = 0
    public var dividerThickness: CGFloat = 1
    public var arrangedSubviews: [NSView] { return subviews }
    public override init() { super.init() }
    public func addArrangedSubview(_ v: NSView) { addSubview(v) }
    public func setVertical(_ v: Int32) { isVertical = v != 0 }
    open override func layout() {
        let n = subviews.count
        if n == 0 { return }
        if isVertical {
            let total = max(0, frame.size.width - dividerThickness * CGFloat(n - 1))
            var widths: [CGFloat] = []
            var fixed: CGFloat = 0
            var flex = 0
            for v in subviews {
                if v.frame.size.width > 0 && v.frame.size.width < 1_000_000 { widths.append(v.frame.size.width); fixed += v.frame.size.width }
                else { widths.append(0); flex += 1 }
            }
            if flex > 0 {
                let each = max(0, (total - fixed) / CGFloat(flex))
                for i in 0..<n where widths[i] == 0 { widths[i] = each }
            } else if fixed > 0 {
                let scale = total / fixed
                for i in 0..<n { widths[i] *= scale }
            }
            var x: CGFloat = 0
            for i in 0..<n {
                subviews[i].frame = CGRect(x: x, y: 0, width: widths[i], height: frame.size.height)
                x += widths[i] + dividerThickness
            }
        } else {
            let total = max(0, frame.size.height - dividerThickness * CGFloat(n - 1))
            let each = total / CGFloat(n)
            var y: CGFloat = 0
            for i in 0..<n {
                subviews[i].frame = CGRect(x: 0, y: y, width: frame.size.width, height: each)
                y += each + dividerThickness
            }
        }
    }
}

@objc(NSTabViewController)
open class NSTabViewController: NSViewController {
    public var tabViewItems: [NSTabViewItem] = []
    public var selectedTabViewItemIndex: Int = 0
    public var tabStyle: Int = 0
    public override init() { super.init() }
    public func addTabViewItem(_ item: NSTabViewItem) {
        tabViewItems.append(item)
        if let vc = item.viewController {
            addChild(vc)
            if tabViewItems.count > 1 { vc.view.isHidden = true }
        }
    }
    public func removeTabViewItem(_ item: NSTabViewItem) {
        tabViewItems.removeAll { $0 === item }
    }
    public var selectedTabViewItem: NSTabViewItem? {
        get { return selectedTabViewItemIndex < tabViewItems.count ? tabViewItems[selectedTabViewItemIndex] : nil }
        set {
            if let nv = newValue, let idx = tabViewItems.firstIndex(where: { $0 === nv }) { selectTab(at: idx) }
        }
    }
    public func selectTab(at index: Int) {
        guard index >= 0 && index < tabViewItems.count else { return }
        for (i, item) in tabViewItems.enumerated() {
            item.viewController?.view.isHidden = i != index
        }
        selectedTabViewItemIndex = index
        tabViewItems[index].viewController?.viewWillAppear()
        tabViewItems[index].viewController?.viewDidAppear()
    }
    open override func viewDidLoad() { super.viewDidLoad() }
}

@objc(NSTabViewItem)
open class NSTabViewItem: NSObject {
    public var viewController: NSViewController?
    public var label: String = ""
    public var identifier: Any? = ""
    public var color: NSColor = NSColor.controlBackgroundColor
    public override init() { super.init() }
    public init(viewController: NSViewController) {
        self.viewController = viewController
        self.label = viewController.title ?? ""
        super.init()
    }
    public class func tabViewItem(withViewController vc: NSViewController) -> NSTabViewItem {
        return NSTabViewItem(viewController: vc)
    }
}

// =====================================================================
// NSTableView / NSOutlineView / NSCollectionView
// =====================================================================

public protocol NSTableViewDataSource: AnyObject {
    func numberOfRows(in tableView: NSTableView) -> Int
    func tableView(_ tableView: NSTableView, objectValueFor tableColumn: NSTableColumn?, row: Int) -> Any?
    func tableView(_ tableView: NSTableView, setObjectValue object: Any?, for tableColumn: NSTableColumn?, row: Int)
    func tableView(_ tableView: NSTableView, sortDescriptorsDidChange oldDescriptors: [NSSortDescriptor])
}
public extension NSTableViewDataSource {
    func tableView(_ tableView: NSTableView, objectValueFor tableColumn: NSTableColumn?, row: Int) -> Any? { return nil }
    func tableView(_ tableView: NSTableView, setObjectValue object: Any?, for tableColumn: NSTableColumn?, row: Int) {}
    func tableView(_ tableView: NSTableView, sortDescriptorsDidChange oldDescriptors: [NSSortDescriptor]) {}
}

public protocol NSTableViewDelegate: NSControlTextEditingDelegate {
    func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView?
    func tableView(_ tableView: NSTableView, heightOfRow row: Int) -> CGFloat
    func tableViewSelectionDidChange(_ notification: NSNotification)
    func tableView(_ tableView: NSTableView, shouldSelectRow row: Int) -> Bool
    func tableView(_ tableView: NSTableView, didAdd rowView: NSTableRowView, forRow row: Int)
    func tableView(_ tableView: NSTableView, willDisplayCell cell: Any, for tableColumn: NSTableColumn?, row: Int)
    func tableView(_ tableView: NSTableView, sortDescriptorsDidChange oldDescriptors: [NSSortDescriptor])
}
public extension NSTableViewDelegate {
    func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? { return nil }
    func tableView(_ tableView: NSTableView, heightOfRow row: Int) -> CGFloat { return 20 }
    func tableViewSelectionDidChange(_ notification: NSNotification) {}
    func tableView(_ tableView: NSTableView, shouldSelectRow row: Int) -> Bool { return true }
    func tableView(_ tableView: NSTableView, didAdd rowView: NSTableRowView, forRow row: Int) {}
    func tableView(_ tableView: NSTableView, willDisplayCell cell: Any, for tableColumn: NSTableColumn?, row: Int) {}
    func tableView(_ tableView: NSTableView, sortDescriptorsDidChange oldDescriptors: [NSSortDescriptor]) {}
}

@objc(NSTableColumn)
open class NSTableColumn: NSObject {
    public var identifier: String
    public var title: String = ""
    public var width: CGFloat = 100
    public var minWidth: CGFloat = 10
    public var maxWidth: CGFloat = 10000
    public var resizingMask: Int = 0
    public var isEditable: Bool = false
    public var sortDescriptorPrototype: NSSortDescriptor? = nil
    public var headerCell: NSTableHeaderCell = NSTableHeaderCell()
    public weak var tableView: NSTableView? = nil
    public init(identifier: String) {
        self.identifier = identifier
        self.title = identifier
        super.init()
    }
    public override init() { self.identifier = ""; super.init() }
    public func setWidth(_ w: CGFloat) { width = w }
    public func setMinWidth(_ w: CGFloat) { minWidth = w }
    public func setMaxWidth(_ w: CGFloat) { maxWidth = w }
    public func setTitle(_ t: String) { title = t }
    public func setEditable(_ e: Bool) { isEditable = e }
    public func setResizingMask(_ m: Int) { resizingMask = m }
    public func setHeaderCell(_ c: NSTableHeaderCell) { headerCell = c }
}

@objc(NSTableHeaderCell)
open class NSTableHeaderCell: NSObject {
    public var stringValue: String = ""
    public override init() { super.init() }
}

@objc(NSTableRowView)
open class NSTableRowView: NSView {
    public var isSelected: Bool = false
    public var isGroupRowStyle: Bool = false
    public override init() { super.init() }
}

@objc(NSTableCellView)
open class NSTableCellView: NSView {
    public var textField: NSTextField? = nil
    public var imageView: NSImageView? = nil
    public var objectValue: Any? = nil
    public var row: Int = -1
    public override init() { super.init() }
    public func setTextField(_ tf: NSTextField?) { textField = tf; if let tf { addSubview(tf) } }
    public func setObjectValue(_ v: Any?) {
        objectValue = v
        if let s = v as? String { textField?.stringValue = s }
        else if let s = v as? NSString { textField?.stringValue = String(cString: s.utf8String!) }
        else if let n = v as? NSNumber { textField?.stringValue = "\(n.intValue)" }
    }
}

@objc(NSTableView)
open class NSTableView: NSView {
    public var tableColumns: [NSTableColumn] = []
    public var numberOfRows: Int = 0
    public weak var dataSource: (any NSTableViewDataSource)? = nil
    public weak var delegate: (any NSTableViewDelegate)? = nil
    public var rowHeight: CGFloat = 20
    public var intercellSpacing: CGSize = CGSize(width: 2, height: 2)
    public var usesAlternatingRowBackgroundColors: Bool = false
    public var allowsMultipleSelection: Bool = false
    public var allowsEmptySelection: Bool = true
    public var columnAutoresizingStyle: Int = 0
    public var gridStyleMask: Int = 0
    public var headerView: NSTableHeaderView? = nil
    public var selectedRow: Int = -1
    public var selectedRowIndexes: IndexSet = IndexSet()
    public var sortDescriptors: [NSSortDescriptor] = []
    public var rowViewList: [NSTableRowView] = []
    public var cellViews: [NSTableCellView] = []
    public var editingRow: Int = -1
    public var editingColumn: Int = -1
    public var doubleAction: String? = nil
    public var target: AnyObject? = nil
    public var action: String? = nil
    public var style: Int = 0
    public var usesAutomaticRowHeights: Bool = false
    public var gridView: NSGridView? = nil

    public override init() { super.init() }
    public override init(frame: CGRect) { super.init(frame: frame) }

    public func addTableColumn(_ c: NSTableColumn) {
        c.tableView = self
        tableColumns.append(c)
    }
    public func removeTableColumn(_ c: NSTableColumn) {
        tableColumns.removeAll { $0 === c }
    }
    public func column(withIdentifier id: String) -> Int {
        return tableColumns.firstIndex(where: { $0.identifier == id }) ?? -1
    }
    public func tableColumn(withIdentifier id: String) -> NSTableColumn? {
        let i = column(withIdentifier: id)
        return i >= 0 ? tableColumns[i] : nil
    }
    public func numberOfColumns() -> Int { return tableColumns.count }
    public func makeView(withIdentifier id: String, owner: AnyObject?) -> NSView? {
        return cellViews.first { ($0.identifier ?? "") == id }
    }
    public func reloadData() {
        if let ds = dataSource as? NSTableViewDataSource {
            numberOfRows = ds.numberOfRows(in: self)
        } else if let ds = dataSource, _responds(ds, "numberOfRowsInTableView:") {
            if let r = _sendSelector(ds, "numberOfRowsInTableView:", self) {
                numberOfRows = Int(bitPattern: r)
            }
        }
        _rebuildViews()
        needsDisplay = true
    }
    public func reloadDataForRowIndexes(_ indexes: IndexSet, columnIndexes: IndexSet) { _rebuildViews() }
    public func noteNumberOfRowsChanged() { reloadData() }
    public func numberOfSelectedRows() -> Int { return selectedRowIndexes.count }
    public func selectRowIndexes(_ indexes: IndexSet, byExtendingSelection extend: Bool) {
        if !allowsMultipleSelection || !extend { selectedRowIndexes = IndexSet() }
        for i in indexes { selectedRowIndexes.insert(i) }
        selectedRow = selectedRowIndexes.min() ?? -1
        for rv in rowViewList { rv.isSelected = selectedRowIndexes.contains(rv.tag) }
        if let d = delegate as? NSTableViewDelegate {
            d.tableViewSelectionDidChange(_nsNote("NSTableViewSelectionDidChangeNotification", self))
        } else if let d = delegate, _responds(d, "tableViewSelectionDidChange:") {
            _ = _sendSelector(d, "tableViewSelectionDidChange:", _nsNote("NSTableViewSelectionDidChangeNotification", self))
        }
    }
    public func selectRowIndexes(_ indexes: IndexSet) { selectRowIndexes(indexes, byExtendingSelection: false) }
    public func deselectRow(_ row: Int) {
        selectedRowIndexes.remove(row)
        selectedRow = selectedRowIndexes.min() ?? -1
    }
    public func deselectAll(_ sender: AnyObject?) {
        selectedRowIndexes = IndexSet()
        selectedRow = -1
    }
    public func selectedRowIndexesValue() -> IndexSet { return selectedRowIndexes }
    public func row(for view: NSView) -> Int {
        if let cv = view as? NSTableCellView { return cv.row }
        return -1
    }
    public func view(atColumn column: Int, row: Int, makeIfNecessary: Bool) -> NSView? {
        for v in cellViews where v.row == row {
            if let tf = v.textField, tf.tag == column { return v }
        }
        return nil
    }
    public func rowView(atRow row: Int, makeIfNecessary: Bool) -> NSTableRowView? {
        if row >= 0 && row < rowViewList.count { return rowViewList[row] }
        return nil
    }
    public func rect(ofRow row: Int) -> CGRect {
        var y: CGFloat = 0
        for i in 0..<min(row, rowViewList.count) { y += rowViewList[i].frame.size.height + intercellSpacing.height }
        let h = row < rowViewList.count ? rowViewList[row].frame.size.height : rowHeight
        return CGRect(x: 0, y: y, width: frame.size.width, height: h)
    }
    public func rect(ofColumn column: Int) -> CGRect {
        var x: CGFloat = 0
        for i in 0..<min(column, tableColumns.count) { x += tableColumns[i].width + intercellSpacing.width }
        let w = column < tableColumns.count ? tableColumns[column].width : 0
        return CGRect(x: x, y: 0, width: w, height: frame.size.height)
    }
    public func beginUpdates() {}
    public func endUpdates() { reloadData() }
    public func insertRows(at indexes: IndexSet, withAnimation animation: Int) { reloadData() }
    public func removeRows(at indexes: IndexSet, withAnimation animation: Int) { reloadData() }
    public func moveRow(at oldIndex: Int, to newIndex: Int) { reloadData() }
    public func scrollRowToVisible(_ row: Int) {}
    public func scrollColumnToVisible(_ column: Int) {}
    public func editColumn(_ column: Int, row: Int, with event: NSEvent?, select: Bool) {
        editingRow = row; editingColumn = column
    }
    public func setIndicatorImage(_ image: NSImage?, in tableColumn: NSTableColumn?) {}
    public func setHighlightedTableColumn(_ c: NSTableColumn?) {}
    public func setSortDescriptors(_ d: [NSSortDescriptor]) {
        let old = sortDescriptors
        sortDescriptors = d
        if let del = delegate as? NSTableViewDelegate {
            del.tableView(self, sortDescriptorsDidChange: old)
        }
    }

    /// Resolve the cell value for a column/row via the data source protocol or
    /// ObjC selectors.
    public func _p18ObjectValue(_ col: NSTableColumn?, _ row: Int) -> Any? {
        if let ds = dataSource as? NSTableViewDataSource {
            return ds.tableView(self, objectValueFor: col, row: row)
        }
        return nil
    }

    private func _rebuildViews() {
        for v in subviews { v.removeFromSuperview() }
        rowViewList = []
        cellViews = []
        let n = max(0, numberOfRows)
        var y: CGFloat = 0
        let totalW = max(frame.size.width, tableColumns.reduce(0) { $0 + $1.width + intercellSpacing.width })
        for r in 0..<n {
            var h = rowHeight
            if let del = delegate as? NSTableViewDelegate {
                h = del.tableView(self, heightOfRow: r)
            }
            let rv = NSTableRowView()
            rv.frame = CGRect(x: 0, y: y, width: totalW, height: h)
            rv.tag = r
            rv.isSelected = selectedRowIndexes.contains(r)
            if let ds = dataSource as? NSTableViewDataSource, let del = delegate as? NSTableViewDelegate {
                var x: CGFloat = 0
                for (ci, col) in tableColumns.enumerated() {
                    let cellRect = CGRect(x: x, y: 0, width: col.width, height: h)
                    if let cv = del.tableView(self, viewFor: col, row: r) {
                        if let tcv = cv as? NSTableCellView {
                            tcv.row = r
                            if tcv.textField == nil {
                                let tf = NSTextField.labelWithString("")
                                tf.frame = cellRect
                                tcv.setTextField(tf)
                            }
                            tcv.textField?.tag = ci
                            if tcv.objectValue == nil {
                                tcv.setObjectValue(ds.tableView(self, objectValueFor: col, row: r))
                            } else if let s = tcv.objectValue as? String {
                                tcv.textField?.stringValue = s
                            }
                            cellViews.append(tcv)
                        }
                        cv.frame = cellRect
                        rv.addSubview(cv)
                    }
                    x += col.width + intercellSpacing.width
                }
            } else {
                // Data-source-only mode: synthesize a label per column.
                var x: CGFloat = 0
                for (ci, col) in tableColumns.enumerated() {
                    let cellRect = CGRect(x: x, y: 0, width: col.width, height: h)
                    let cell = NSTableCellView()
                    cell.frame = cellRect
                    cell.row = r
                    let tf = NSTextField.labelWithString("")
                    tf.frame = CGRect(x: 2, y: 0, width: col.width - 4, height: h)
                    tf.tag = ci
                    cell.setTextField(tf)
                    if let ds = dataSource as? NSTableViewDataSource {
                        cell.setObjectValue(ds.tableView(self, objectValueFor: col, row: r))
                    }
                    cellViews.append(cell)
                    rv.addSubview(cell)
                    x += col.width + intercellSpacing.width
                }
            }
            addSubview(rv)
            rowViewList.append(rv)
            y += h + intercellSpacing.height
        }
        _p18UpdateHeight(y)
    }

    private func _p18UpdateHeight(_ contentH: CGFloat) {
        if frame.size.height == 0 { frame.size.height = contentH }
    }

    open override func draw(_ dirtyRect: CGRect) {
        guard let ctx = NSGraphicsContext.current()?.cg else { return }
        let bg = backgroundColor ?? NSColor.controlBackgroundColor
        ctx.setFillColor(bg.cgColorValue)
        ctx.fill(CGRect(origin: .zero, size: bounds.size))
        if usesAlternatingRowBackgroundColors {
            for (i, rv) in rowViewList.enumerated() where i % 2 == 1 {
                ctx.setFillColor(CGColor(red: 0.96, green: 0.96, blue: 0.96, alpha: 1))
                ctx.fill(rv.frame)
            }
        }
        for rv in rowViewList {
            if rv.isSelected {
                ctx.setFillColor(NSColor.selectedContentBackgroundColor.cgColorValue)
                ctx.fill(rv.frame)
            }
            for cv in rv.subviews { cv.renderInto(ctx, origin: rv.frame.origin) }
        }
        if gridStyleMask & 1 != 0 {
            ctx.setStrokeColor(CGColor(red: 0.8, green: 0.8, blue: 0.8, alpha: 1))
            ctx.setLineWidth(1)
            for rv in rowViewList { ctx.stroke(rv.frame) }
        }
    }

    open override func mouseDown(with event: NSEvent) {
        let p = convertPoint(event.location, from: nil)
        for (i, rv) in rowViewList.enumerated() {
            if rv.frame.contains(p) {
                if let del = delegate as? NSTableViewDelegate, !del.tableView(self, shouldSelectRow: i) { return }
                selectRowIndexes(IndexSet(integer: i), byExtendingSelection: event.modifierFlags.contains(.command) || event.modifierFlags.contains(.shift))
                if event.clickCount >= 2, let a = action {
                    _ = NSApplication.sharedApplication().sendAction(a, to: target, from: self)
                }
                return
            }
        }
        deselectAll(nil)
    }
    open override func keyDown(with event: NSEvent) {
        if event.keyCode == 125 { // down arrow
            let next = min(numberOfRows - 1, selectedRow + 1)
            if next >= 0 { selectRowIndexes(IndexSet(integer: next), byExtendingSelection: false) }
        } else if event.keyCode == 126 {
            let prev = max(0, selectedRow - 1)
            if numberOfRows > 0 { selectRowIndexes(IndexSet(integer: prev), byExtendingSelection: false) }
        } else if event.keyCode == 36, let a = action {
            _ = NSApplication.sharedApplication().sendAction(a, to: target, from: self)
        } else {
            super.keyDown(with: event)
        }
    }
}

@objc(NSTableHeaderView)
open class NSTableHeaderView: NSView {
    public weak var tableView: NSTableView? = nil
    public override init() { super.init() }
}

public protocol NSOutlineViewDataSource: AnyObject {
    func outlineView(_ outlineView: NSOutlineView, numberOfChildrenOfItem item: Any?) -> Int
    func outlineView(_ outlineView: NSOutlineView, child index: Int, ofItem item: Any?) -> Any
    func outlineView(_ outlineView: NSOutlineView, isItemExpandable item: Any) -> Bool
    func outlineView(_ outlineView: NSOutlineView, objectValueFor tableColumn: NSTableColumn?, byItem item: Any?) -> Any?
    func outlineView(_ outlineView: NSOutlineView, setObjectValue object: Any?, for tableColumn: NSTableColumn?, byItem item: Any?)
}
public extension NSOutlineViewDataSource {
    func outlineView(_ outlineView: NSOutlineView, isItemExpandable item: Any) -> Bool { return false }
    func outlineView(_ outlineView: NSOutlineView, objectValueFor tableColumn: NSTableColumn?, byItem item: Any?) -> Any? { return nil }
    func outlineView(_ outlineView: NSOutlineView, setObjectValue object: Any?, for tableColumn: NSTableColumn?, byItem item: Any?) {}
}

public protocol NSOutlineViewDelegate: NSControlTextEditingDelegate {
    func outlineView(_ outlineView: NSOutlineView, viewFor tableColumn: NSTableColumn?, item: Any) -> NSView?
    func outlineView(_ outlineView: NSOutlineView, isGroupItem item: Any) -> Bool
    func outlineView(_ outlineView: NSOutlineView, shouldSelectItem item: Any) -> Bool
    func outlineView(_ outlineView: NSOutlineView, heightOfRowByItem item: Any) -> CGFloat
    func outlineViewSelectionDidChange(_ notification: NSNotification)
}
public extension NSOutlineViewDelegate {
    func outlineView(_ outlineView: NSOutlineView, viewFor tableColumn: NSTableColumn?, item: Any) -> NSView? { return nil }
    func outlineView(_ outlineView: NSOutlineView, isGroupItem item: Any) -> Bool { return false }
    func outlineView(_ outlineView: NSOutlineView, shouldSelectItem item: Any) -> Bool { return true }
    func outlineView(_ outlineView: NSOutlineView, heightOfRowByItem item: Any) -> CGFloat { return 20 }
    func outlineViewSelectionDidChange(_ notification: NSNotification) {}
}

@objc(NSOutlineView)
open class NSOutlineView: NSTableView {
    public weak var outlineDataSource: AnyObject? = nil
    public weak var outlineDelegate: AnyObject? = nil
    public var expandedItems: [Any] = []
    public var displayedItems: [Any] = []
    public var levels: [Int] = []
    private var _displayedRows: [(item: Any?, level: Int, isExpandable: Bool)] = []

    public override init() { super.init() }

    public func setDataSource(_ ds: AnyObject?) { outlineDataSource = ds }
    public func setDelegate(_ d: AnyObject?) { outlineDelegate = d }
    public func dataSourceValue() -> AnyObject? { return outlineDataSource }
    public func delegateValue() -> AnyObject? { return outlineDelegate }
    public func reloadItem(_ item: Any?, reloadChildren: Bool) {
        if let it = item, reloadChildren { expandedItems.removeAll { _p18IsDescendant($0, of: it) } }
        reloadData()
    }
    private func _p18IsDescendant(_ candidate: Any, of item: Any) -> Bool {
        guard let ds = outlineDataSource as? NSOutlineViewDataSource else { return false }
        let n = ds.outlineView(self, numberOfChildrenOfItem: item)
        for i in 0..<n {
            let c = ds.outlineView(self, child: i, ofItem: item)
            if _p18Same(c, candidate) { return true }
            if _p18IsDescendant(candidate, of: c) { return true }
        }
        return false
    }
    public func _p18Same(_ a: Any, _ b: Any) -> Bool {
        if let sa = a as? String, let sb = b as? String { return sa == sb }
        if let na = a as? NSNumber, let nb = b as? NSNumber { return na.intValue == nb.intValue }
        if let x = a as AnyObject?, let y = b as AnyObject? { return x === y }
        return false
    }
    public func isItemExpanded(_ item: Any?) -> Bool {
        guard let item else { return false }
        return expandedItems.contains { _p18Same($0, item) }
    }
    public func _p18IsExpandable(_ item: Any) -> Bool {
        guard let ds = outlineDataSource as? NSOutlineViewDataSource else { return false }
        return ds.outlineView(self, isItemExpandable: item)
    }
    public func expandItem(_ item: Any?) {
        guard let item else { return }
        if !isItemExpanded(item) { expandedItems.append(item) }
        reloadData()
    }
    public func collapseItem(_ item: Any?) {
        guard let item else { return }
        expandedItems.removeAll { _p18Same($0, item) }
        reloadData()
    }
    public func item(atRow row: Int) -> Any? {
        return row >= 0 && row < _displayedRows.count ? _displayedRows[row].item : nil
    }
    public func row(forItem item: Any?) -> Int {
        guard let item else { return -1 }
        for (i, r) in _displayedRows.enumerated() where r.item != nil && _p18Same(r.item!, item) { return i }
        return -1
    }
    public func level(ofRow row: Int) -> Int {
        return row >= 0 && row < _displayedRows.count ? _displayedRows[row].level : 0
    }
    public func numberOfChildren(ofItem item: Any?) -> Int {
        guard let ds = outlineDataSource as? NSOutlineViewDataSource else { return 0 }
        return ds.outlineView(self, numberOfChildrenOfItem: item)
    }
    public func child(_ index: Int, ofItem item: Any?) -> Any? {
        guard let ds = outlineDataSource as? NSOutlineViewDataSource else { return nil }
        return ds.outlineView(self, child: index, ofItem: item)
    }

    private func _p18Flatten(_ item: Any?, level: Int) {
        guard let ds = outlineDataSource as? NSOutlineViewDataSource else { return }
        let n = ds.outlineView(self, numberOfChildrenOfItem: item)
        for i in 0..<n {
            let c = ds.outlineView(self, child: i, ofItem: item)
            let expandable = ds.outlineView(self, isItemExpandable: c)
            _displayedRows.append((c, level, expandable))
            if expandable && isItemExpanded(c) { _p18Flatten(c, level: level + 1) }
        }
    }

    open override func reloadData() {
        _displayedRows = []
        _p18Flatten(nil, level: 0)
        displayedItems = _displayedRows.map { $0.item as Any }
        levels = _displayedRows.map { $0.level }
        numberOfRows = _displayedRows.count
        _p18RebuildOutline()
        needsDisplay = true
    }

    private func _p18RebuildOutline() {
        for v in subviews { v.removeFromSuperview() }
        rowViewList = []
        cellViews = []
        var y: CGFloat = 0
        let totalW = max(frame.size.width, tableColumns.reduce(0) { $0 + $1.width + intercellSpacing.width })
        for (r, entry) in _displayedRows.enumerated() {
            let h = rowHeight
            let rv = NSTableRowView()
            rv.frame = CGRect(x: 0, y: y, width: totalW, height: h)
            rv.tag = r
            rv.isSelected = selectedRowIndexes.contains(r)
            var x: CGFloat = 0
            for (ci, col) in tableColumns.enumerated() {
                let indent = CGFloat(entry.level) * 16
                let cellRect = CGRect(x: x, y: 0, width: col.width, height: h)
                let cell = NSTableCellView()
                cell.frame = cellRect
                cell.row = r
                let tf = NSTextField.labelWithString("")
                tf.frame = CGRect(x: 2 + indent, y: 0, width: max(10, col.width - 4 - indent), height: h)
                tf.tag = ci
                cell.setTextField(tf)
                if let del = outlineDelegate as? NSOutlineViewDelegate {
                    if let cv = del.outlineView(self, viewFor: col, item: entry.item as Any) {
                        cv.frame = cellRect
                        if let tcv = cv as? NSTableCellView {
                            tcv.row = r
                            if tcv.textField == nil { tcv.setTextField(tf) }
                            tcv.textField?.tag = ci
                            cellViews.append(tcv)
                        }
                        rv.addSubview(cv)
                    } else if let ds = outlineDataSource as? NSOutlineViewDataSource {
                        cell.setObjectValue(ds.outlineView(self, objectValueFor: col, byItem: entry.item))
                        cellViews.append(cell)
                        rv.addSubview(cell)
                    }
                } else if let ds = outlineDataSource as? NSOutlineViewDataSource {
                    cell.setObjectValue(ds.outlineView(self, objectValueFor: col, byItem: entry.item))
                    cellViews.append(cell)
                    rv.addSubview(cell)
                }
                x += col.width + intercellSpacing.width
            }
            addSubview(rv)
            rowViewList.append(rv)
            y += h + intercellSpacing.height
        }
        if frame.size.height == 0 { frame.size.height = y }
    }
}

public struct IndexSet: Sequence, Equatable {
    private var set: Set<Int>
    public init() { set = [] }
    public init(integer: Int) { set = [integer] }
    public init(_ range: Range<Int>) { set = Set(range) }
    public var count: Int { return set.count }
    public var isEmpty: Bool { return set.isEmpty }
    public var min: Int? { return set.min() }
    public var max: Int? { return set.max() }
    public func contains(_ i: Int) -> Bool { return set.contains(i) }
    public mutating func insert(_ i: Int) { set.insert(i) }
    public mutating func remove(_ i: Int) { set.remove(i) }
    public mutating func removeAll() { set.removeAll() }
    public func makeIterator() -> Set<Int>.Iterator { return set.makeIterator() }
    public func first() -> Int? { return set.min() }
    public func map<T>(_ f: (Int) -> T) -> [T] { return set.sorted().map(f) }
}

@objc(NSCollectionViewItem)
open class NSCollectionViewItem: NSViewController {
    public var imageView: NSImageView? = nil
    public var textField: NSTextField? = nil
    public var isSelected: Bool = false
    public override init() { super.init() }
}

public protocol NSCollectionViewDataSource: AnyObject {
    func collectionView(_ collectionView: NSCollectionView, numberOfItemsInSection section: Int) -> Int
    func collectionView(_ collectionView: NSCollectionView, itemForRepresentedObjectAt indexPath: IndexPath) -> NSCollectionViewItem
}
public extension NSCollectionViewDataSource {
    func numberOfSections(in collectionView: NSCollectionView) -> Int { return 1 }
    func collectionView(_ collectionView: NSCollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> NSView { return NSView() }
}

public protocol NSCollectionViewDelegate: AnyObject {
    func collectionView(_ collectionView: NSCollectionView, didSelectItemsAt indexPaths: Set<IndexPath>)
    func collectionView(_ collectionView: NSCollectionView, didDeselectItemsAt indexPaths: Set<IndexPath>)
}
public extension NSCollectionViewDelegate {
    func collectionView(_ collectionView: NSCollectionView, didSelectItemsAt indexPaths: Set<IndexPath>) {}
    func collectionView(_ collectionView: NSCollectionView, didDeselectItemsAt indexPaths: Set<IndexPath>) {}
}

@objc(NSCollectionView)
open class NSCollectionView: NSView {
    public weak var dataSource: (any NSCollectionViewDataSource)? = nil
    public weak var delegate: (any NSCollectionViewDelegate)? = nil
    public var itemSize: CGSize = CGSize(width: 50, height: 50)
    public var minimumInteritemSpacing: CGFloat = 10
    public var minimumLineSpacing: CGFloat = 10
    public var maxNumberOfColumns: Int = 0
    public var isSelectable: Bool = true
    public var allowsMultipleSelection: Bool = false
    public var selectionIndexPaths: Set<IndexPath> = []
    public var backgroundColors: [NSColor]? = nil
    public var collectionViewLayout: AnyObject? = nil
    public var visibleItems: [NSCollectionViewItem] = []
    public var itemPrototype: NSCollectionViewItem? = nil

    public override init() { super.init() }

    public func numberOfItems(inSection section: Int) -> Int {
        guard let ds = dataSource as? NSCollectionViewDataSource else { return 0 }
        return ds.collectionView(self, numberOfItemsInSection: section)
    }
    public func numberOfSections() -> Int {
        guard let ds = dataSource as? NSCollectionViewDataSource else { return 0 }
        return ds.numberOfSections(in: self)
    }
    public func reloadData() {
        for v in subviews { v.removeFromSuperview() }
        visibleItems = []
        guard let ds = dataSource as? NSCollectionViewDataSource else { return }
        let sections = ds.numberOfSections(in: self)
        var y: CGFloat = 0
        let w = max(1, frame.size.width)
        let cols = maxNumberOfColumns > 0 ? maxNumberOfColumns : max(1, Int((w + minimumInteritemSpacing) / (itemSize.width + minimumInteritemSpacing)))
        for s in 0..<sections {
            let n = ds.collectionView(self, numberOfItemsInSection: s)
            for i in 0..<n {
                let idx = IndexPath(indexes: [s, i])
                let item = ds.collectionView(self, itemForRepresentedObjectAt: idx)
                let col = i % cols
                let row = i / cols
                item.view.frame = CGRect(x: CGFloat(col) * (itemSize.width + minimumInteritemSpacing),
                                         y: y + CGFloat(row) * (itemSize.height + minimumLineSpacing),
                                         width: itemSize.width, height: itemSize.height)
                item.isSelected = selectionIndexPaths.contains(idx)
                item.representedObject = idx as AnyObject
                visibleItems.append(item)
                addSubview(item.view)
            }
            let rows = (n + cols - 1) / cols
            y += CGFloat(rows) * (itemSize.height + minimumLineSpacing)
        }
        if frame.size.height == 0 { frame.size.height = y }
    }
    public func selectItems(at indexPaths: Set<IndexPath>, scrollPosition: Int) {
        if !allowsMultipleSelection { selectionIndexPaths = [] }
        for p in indexPaths { selectionIndexPaths.insert(p) }
        for it in visibleItems { if let ip = it.representedObject as? IndexPath { it.isSelected = selectionIndexPaths.contains(ip) } }
        (delegate as? NSCollectionViewDelegate)?.collectionView(self, didSelectItemsAt: indexPaths)
    }
    public func deselectItems(at indexPaths: Set<IndexPath>) {
        for p in indexPaths { selectionIndexPaths.remove(p) }
        for it in visibleItems { if let ip = it.representedObject as? IndexPath { it.isSelected = selectionIndexPaths.contains(ip) } }
        (delegate as? NSCollectionViewDelegate)?.collectionView(self, didDeselectItemsAt: indexPaths)
    }
    public func indexPath(for item: NSCollectionViewItem) -> IndexPath? {
        return item.representedObject as? IndexPath
    }
    public func item(at indexPath: IndexPath) -> NSCollectionViewItem? {
        return visibleItems.first { ($0.representedObject as? IndexPath) == indexPath }
    }
    public func register(_ itemClass: AnyClass?, forItemWithIdentifier identifier: String) {}
    open override func draw(_ dirtyRect: CGRect) {
        guard let ctx = NSGraphicsContext.current()?.cg else { return }
        ctx.setFillColor((backgroundColors?.first ?? NSColor.controlBackgroundColor).cgColorValue)
        ctx.fill(CGRect(origin: .zero, size: bounds.size))
        for it in visibleItems {
            if it.isSelected {
                ctx.setFillColor(NSColor.selectedContentBackgroundColor.cgColorValue)
                ctx.fill(it.view.frame)
            }
            it.view.renderInto(ctx, origin: it.view.frame.origin)
        }
    }
}

// =====================================================================
// NSOpenPanel / NSSavePanel
// =====================================================================

@objc(NSSavePanel)
open class NSSavePanel: NSObject {
    public var title: String = ""
    public var message: String = ""
    public var nameFieldStringValue: String = ""
    public var directoryURL: URL? = nil
    public var allowedFileTypes: [String]? = nil
    public var allowedContentTypes: [String]? = nil
    public var allowsOtherFileTypes: Bool = true
    public var canCreateDirectories: Bool = true
    public var isExtensionHidden: Bool = false
    public var showsHiddenFiles: Bool = false
    public var url: URL? = nil
    public var accessoryView: NSView? = nil
    public var beginSheetModalWindow: NSWindow? = nil
    public var _modalResponse: Int = 1
    public var sheetCompletion: ((Int) -> Void)? = nil
    public static var _lastCreated: NSSavePanel? = nil

    public override init() { super.init() }
    public class func savePanel() -> NSSavePanel {
        let p = NSSavePanel()
        p.nameFieldStringValue = "Untitled"
        return p
    }
    public func begin(_ completionHandler: @escaping (Int) -> Void) {
        self.sheetCompletion = completionHandler
        let r = self.runModal()
        completionHandler(r)
    }
    public func beginSheetModal(for window: NSWindow?, completionHandler handler: @escaping (Int) -> Void) {
        self.beginSheetModalWindow = window
        self.sheetCompletion = handler
        handler(self.runModal())
    }
    /// Presents the panel through the window server dialog table: the panel
    /// state (title / directory / name field) is published to winsrv, and a
    /// scripted response (dw_ws_dialog_script, or dw_ws_dialog_pick /
    /// dw_ws_dialog_cancel by a test harness) decides the outcome.  Without a
    /// script the panel accepts its current name field, like before.
    @objc public func runModal() -> Int {
        let (resp, paths) = _dwRunPanelDialog(self, kind: 1)
        if resp == 1 {
            if let p = paths.first {
                url = URL(fileURLWithPath: p)
                nameFieldStringValue = URL(fileURLWithPath: p).lastPathComponent
            } else if url == nil, let dir = directoryURL {
                let u = dir.appendingPathComponent(nameFieldStringValue.isEmpty ? "Untitled" : nameFieldStringValue)
                url = u
            }
        } else {
            url = nil
        }
        _modalResponse = resp
        return resp
    }
    public func cancel(_ sender: AnyObject?) { _modalResponse = 0 }
    public func ok(_ sender: AnyObject?) { _modalResponse = 1 }
    public func setTitle(_ t: String) { title = t }
    public func setNameFieldStringValue(_ s: String) { nameFieldStringValue = s }
    public func setDirectoryURL(_ u: URL?) { directoryURL = u }
    public func setAllowedFileTypes(_ t: [String]?) { allowedFileTypes = t }
    public func setCanCreateDirectories(_ b: Bool) { canCreateDirectories = b }
    public func setShowsHiddenFiles(_ b: Bool) { showsHiddenFiles = b }
}

@objc(NSOpenPanel)
open class NSOpenPanel: NSSavePanel {
    public var allowsMultipleSelection: Bool = false
    public var canChooseDirectories: Bool = false
    public var canChooseFiles: Bool = true
    public var resolvesAliases: Bool = true
    public var urls: [URL] = []

    public class func openPanel() -> NSOpenPanel {
        let p = NSOpenPanel()
        return p
    }
    @objc public override func runModal() -> Int {
        let (resp, paths) = _dwRunPanelDialog(self, kind: 0)
        if resp == 1 && !paths.isEmpty {
            urls = paths.map { URL(fileURLWithPath: $0) }
            url = urls.first
        } else if resp == 1 {
            if urls.isEmpty, let u = url { urls = [u] }
            if urls.isEmpty, let dir = directoryURL {
                let u = dir.appendingPathComponent(nameFieldStringValue.isEmpty ? "Untitled" : nameFieldStringValue)
                url = u
                urls = [u]
            }
        } else {
            urls = []
            url = nil
        }
        _modalResponse = resp
        return resp
    }
}

// =====================================================================
// NSStatusBar / NSStatusItem / NSToolbar
// =====================================================================

@objc(NSStatusBar)
open class NSStatusBar: NSObject {
    private static var _system: NSStatusBar? = nil
    public var items: [NSStatusItem] = []
    public class func system() -> NSStatusBar {
        if let s = _system { return s }
        let s = NSStatusBar()!
        _system = s
        return s
    }
    public func statusItem(withLength length: CGFloat) -> NSStatusItem {
        let it = NSStatusItem(length: length)
        items.append(it)
        return it
    }
    public func removeStatusItem(_ item: NSStatusItem) {
        items.removeAll { $0 === item }
        item.statusBar = nil
    }
    public var thickness: CGFloat { return 24 }
}

nonisolated(unsafe) private var _dwBehaviorValue: [UInt: Int] = [:]
nonisolated(unsafe) private var _dwAutosaveNameValue: [UInt: String] = [:]

@objc(NSStatusItem)
open class NSStatusItem: NSObject {
    public var length: CGFloat
    public var visible: Bool = true
    public var button: NSStatusBarButton? = nil
    public weak var statusBar: NSStatusBar? = nil
    public var menu: NSMenu? = nil
    public var isEnabled: Bool = true
    public var toolTip: String? = nil
    public var target: AnyObject? = nil
    public var action: String? = nil
    public var doubleAction: String? = nil
    public init(length: CGFloat) {
        self.length = length
        super.init()
        let b = NSStatusBarButton()
        b.title = ""
        self.button = b
        _dwStatusItemRegister(self)
    }
    public func setLength(_ l: CGFloat) { length = l; _dwStatusItemSync(self) }
    public func setVisible(_ v: Bool) { visible = v; _dwStatusItemSync(self) }
    public func setEnabled(_ e: Bool) { isEnabled = e }
    public func setMenu(_ m: NSMenu?) { menu = m; _dwStatusItemSync(self) }
    public func setToolTip(_ t: String?) { toolTip = t }
    public func setButton(_ b: NSStatusBarButton?) { button = b; _dwStatusItemSync(self) }
    public func popUpMenu(_ menu: NSMenu) {}
    public func sendAction(on mask: Int) -> Int { return 1 }
}

// NSButton side-table storage for the AppKitSurfaceP28 properties that were
// previously fatalError stubs (image / alternateImage / alternateTitle /
// imageScaling / keyEquivalent / keyEquivalentModifierMask / isSpringLoaded).
nonisolated(unsafe) private var _dwBtnImage: [UInt: NSImage] = [:]
nonisolated(unsafe) private var _dwBtnAltImage: [UInt: NSImage] = [:]
nonisolated(unsafe) private var _dwBtnAltTitle: [UInt: String] = [:]
nonisolated(unsafe) private var _dwBtnImageScaling: [UInt: Int] = [:]
nonisolated(unsafe) private var _dwBtnKeyEquiv: [UInt: String] = [:]
nonisolated(unsafe) private var _dwBtnKeyMask: [UInt: UInt] = [:]
nonisolated(unsafe) private var _dwBtnSpring: [UInt: Bool] = [:]

extension NSButton {
    private var _dwKey: UInt { return UInt(bitPattern: UnsafeRawPointer(Unmanaged.passUnretained(self).toOpaque())) }
    public var image: NSImage? {
        get { return _dwBtnImage[_dwKey] }
        set { if let v = newValue { _dwBtnImage[_dwKey] = v } else { _dwBtnImage.removeValue(forKey: _dwKey) } }
    }
    public var alternateImage: NSImage? {
        get { return _dwBtnAltImage[_dwKey] }
        set { if let v = newValue { _dwBtnAltImage[_dwKey] = v } else { _dwBtnAltImage.removeValue(forKey: _dwKey) } }
    }
    public var alternateTitle: String {
        get { return _dwBtnAltTitle[_dwKey] ?? "" }
        set { _dwBtnAltTitle[_dwKey] = newValue }
    }
    public var imageScaling: Int {
        get { return _dwBtnImageScaling[_dwKey] ?? 0 }
        set { _dwBtnImageScaling[_dwKey] = newValue }
    }
    public var keyEquivalent: String {
        get { return _dwBtnKeyEquiv[_dwKey] ?? "" }
        set { _dwBtnKeyEquiv[_dwKey] = newValue }
    }
    public var keyEquivalentModifierMask: NSEvent.ModifierFlags {
        get { return NSEvent.ModifierFlags(rawValue: _dwBtnKeyMask[_dwKey] ?? 0) }
        set { _dwBtnKeyMask[_dwKey] = newValue.rawValue }
    }
    public var isSpringLoaded: Bool {
        get { return _dwBtnSpring[_dwKey] ?? false }
        set { _dwBtnSpring[_dwKey] = newValue }
    }
    @objc(setImage:) public func setImage(_ i: NSImage?) { image = i }
    @objc(image) public func imageValue() -> NSImage? { return image }
    @objc(setAlternateImage:) public func setAlternateImage(_ i: NSImage?) { alternateImage = i }
    @objc(setAlternateTitle:) public func setAlternateTitle(_ t: String?) { alternateTitle = t ?? "" }
    @objc(setKeyEquivalent:) public func setKeyEquivalent(_ k: String) { keyEquivalent = k }
    @objc(setKeyEquivalentModifierMask:) public func setKeyEquivalentModifierMask(_ m: UInt) { keyEquivalentModifierMask = NSEvent.ModifierFlags(rawValue: m) }
    @objc(setImageScaling:) public func setImageScaling(_ s: Int) { imageScaling = s }
}

@objc(NSStatusBarButton)
open class NSStatusBarButton: NSButton {
    public override init() { super.init() }
    public override init(frame: CGRect) { super.init(frame: frame) }
}

@objc(NSToolbar)
open class NSToolbar: NSObject {
    public var identifier: String
    public var items: [NSToolbarItem] = []
    public var visibleItems: [NSToolbarItem]? = nil
    public var allowsUserCustomization: Bool = false
    public var autosavesConfiguration: Bool = false
    public var displayMode: Int = 0
    public var toolbarDisplayMode: Int { get { displayMode } set { displayMode = newValue } }
    public weak var delegate: (any NSToolbarDelegate)? = nil
    public weak var toolbarView: NSView? = nil
    public init(identifier: String) { self.identifier = identifier; super.init() }
    public override init() { self.identifier = "toolbar"; super.init() }
    public func insertItem(withItemIdentifier itemIdentifier: String, at index: Int) {
        let it = NSToolbarItem(itemIdentifier: itemIdentifier)
        if index >= 0 && index <= items.count { items.insert(it, at: index) } else { items.append(it) }
    }
    public func insertItem(_ item: NSToolbarItem, at index: Int) {
        if index >= 0 && index <= items.count { items.insert(item, at: index) } else { items.append(item) }
    }
    public func removeItem(at index: Int) {
        if index >= 0 && index < items.count { items.remove(at: index) }
    }
    public func runCustomizationPalette(_ sender: AnyObject?) {}
    public func validateVisibleItems() {}
}

@objc(NSToolbarItem)
open class NSToolbarItem: NSObject {
    public var itemIdentifier: String
    public var label: String = ""
    public var paletteLabel: String = ""
    public var toolTip: String? = nil
    public var image: NSImage? = nil
    public var view: NSView? = nil
    public var target: AnyObject? = nil
    public var action: String? = nil
    public var isEnabled: Bool = true
    public var isBordered: Bool = false
    public var tag: Int = 0
    public var autovalidates: Bool = true
    public init(itemIdentifier: String) { self.itemIdentifier = itemIdentifier; super.init() }
    public override init() { self.itemIdentifier = ""; super.init() }
    public func setLabel(_ l: String) { label = l }
    public func setPaletteLabel(_ l: String) { paletteLabel = l }
    public func setToolTip(_ t: String?) { toolTip = t }
    public func setImage(_ i: NSImage?) { image = i }
    public func setView(_ v: NSView?) { view = v }
    public func setTarget(_ t: AnyObject?) { target = t }
    public func setAction(_ a: String?) { action = a }
    public func setEnabled(_ e: Bool) { isEnabled = e }
    public func validate() {}
}

@objc(NSToolbarItemGroup)
open class NSToolbarItemGroup: NSToolbarItem {
    public var subitems: [NSToolbarItem] = []
    public var selectionMode: Int = 0
    public var selectedIndex: Int = -1
    public override init() { super.init() }
    public class func group(withItemIdentifier id: String, images: [NSImage], selectionMode: Int, labels: [String]) -> NSToolbarItemGroup {
        let g = NSToolbarItemGroup()
        g.itemIdentifier = id
        g.selectionMode = selectionMode
        g.label = labels.first ?? ""
        return g
    }
}

// =====================================================================
// NSDocument / NSDocumentController (minimal)
// =====================================================================

@objc(NSDocument)
open class NSDocument: NSObject {
    public var fileURL: URL? = nil
    public var fileType: String? = nil
    public var displayName: String = "Untitled"
    public var isDocumentEdited: Bool = false
    public var undoManager: UndoManager? = UndoManager()
    public var windowControllers: [NSWindowController] = []
    public var fileModificationDate: Date? = nil
    public override init() { super.init() }
    open func makeWindowControllers() {}
    open func showWindows() { for wc in windowControllers { wc.showWindow(nil) } }
    open func data(ofType typeName: String) throws -> Data { return Data() }
    open func read(from data: Data, ofType typeName: String) throws {}
    open func write(to url: URL, ofType typeName: String) throws {
        let d = try data(ofType: typeName)
        _ = (d.ns).writeToFile(url.path)
    }
    open func read(from url: URL, ofType typeName: String) throws {
        guard let nsd = NSData(contentsOfFile: url.path) else { return }
        try read(from: Data(nsd), ofType: typeName)
    }
    public func updateChangeCount(_ change: Int) { isDocumentEdited = change != 0 }
    public func addWindowController(_ wc: NSWindowController) {
        windowControllers.append(wc)
        wc.document = self
    }
    public func removeWindowController(_ wc: NSWindowController) {
        windowControllers.removeAll { $0 === wc }
    }
    public func close() {
        for wc in windowControllers { wc.close() }
    }
    open var windowForSheet: NSWindow? { return windowControllers.first?.window }
}

@objc(NSDocumentController)
open class NSDocumentController: NSObject {
    private static var _shared: NSDocumentController? = nil
    public var documents: [NSDocument] = []
    public var documentClass: AnyClass = NSDocument.self
    public var recentDocumentURLs: [URL] = []
    public class func sharedDocumentController() -> NSDocumentController {
        if let s = _shared { return s }
        let s = NSDocumentController()!
        _shared = s
        return s
    }
    open func newDocument(_ sender: AnyObject?) -> NSDocument? {
        let d = NSDocument()
        documents.append(d)
        return d
    }
    /// Opens a document: an existing file URL (or open-panel result) is read
    /// into a new document of `documentClass` (kind/creator nil, i.e. any
    /// readable file) and added to the document list.  With no URL, a
    /// NSOpenPanel picks one first (runModal through the window server dialog
    /// table, so the harness can script the choice).
    open func openDocument(_ sender: AnyObject?) {
        let panel = NSOpenPanel.openPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        if panel.runModal() == 1, let u = panel.url {
            _ = self.openDocument(withContentsOf: u, display: true)
        }
    }
    public func addDocument(_ d: NSDocument) { if !documents.contains(where: { $0 === d }) { documents.append(d) } }
    public func removeDocument(_ d: NSDocument) { documents.removeAll { $0 === d } }
    public func document(for url: URL) -> NSDocument? { return documents.first { $0.fileURL == url } }
    public func currentDocument() -> NSDocument? { return documents.last }
    public var hasEditedDocuments: Bool { return documents.contains { $0.isDocumentEdited } }
    open func clearRecentDocuments(_ sender: AnyObject?) { recentDocumentURLs.removeAll() }
}

// =====================================================================
// NSTextView editing: caret, selection, clipboard, undo
// =====================================================================

extension NSTextView {
    public func _p18EnsureState() {}
}

// =====================================================================
// NSWindow additions: sheets, fullscreen, miniaturize/zoom, screen info
// =====================================================================

extension NSWindow {
    public var sheets: [NSWindow] { return _p18Sheets }
    public func beginSheet(_ sheetWindow: NSWindow, completionHandler handler: ((Int) -> Void)?) {
        _p18Sheets.append(sheetWindow)
        _p18SheetCompletion = handler
        sheetWindow.isVisible = true
        sheetWindow.sheetParent = self
        sheetWindow.viewWillAppearSheet()
    }
    public func beginSheet(_ view: NSView, completionHandler handler: ((Int) -> Void)?) {
        let w = NSWindow(contentRect: view.frame, styleMask: 0, backing: 2, defer: false)
        w.contentView = view
        beginSheet(w, completionHandler: handler)
    }
    public func endSheet(_ sheetWindow: NSWindow) {
        _p18Sheets.removeAll { $0 === sheetWindow }
        sheetWindow.isVisible = false
        sheetWindow.sheetParent = nil
        sheetWindow.viewDidDisappearSheet()
        if let h = _p18SheetCompletion { h(1); _p18SheetCompletion = nil }
    }
    public func endSheet(_ sheetWindow: NSWindow, returnCode: Int) {
        _p18Sheets.removeAll { $0 === sheetWindow }
        sheetWindow.isVisible = false
        sheetWindow.sheetParent = nil
        if let h = _p18SheetCompletion { h(returnCode); _p18SheetCompletion = nil }
    }
    public func viewWillAppearSheet() {}
    public func viewDidDisappearSheet() {}
    public func toggleFullScreen(_ sender: AnyObject?, completion: (() -> Void)?) {
        isZoomed.toggle()
        completion?()
    }
    public func zoom(_ sender: AnyObject?) {
        isZoomed.toggle()
        if isZoomed {
            _p18SavedFrame = frame
            frame = CGRect(x: screenFrame.minX, y: screenFrame.minY, width: screenFrame.width, height: screenFrame.height)
        } else if let f = _p18SavedFrame {
            frame = f
        }
    }
    public func performZoom(_ sender: AnyObject?) { zoom(sender) }
    public func setFrameUsingName(_ name: String) -> Bool { return false }
    public func saveFrame(usingName name: String) {}
    public var backingScaleFactor: CGFloat {
        // Follow the screen that contains the window (multi-monitor: 1.0 on a
        // standard display, 2.0 on Retina).  Falls back to a screen matching
        // `screenFrame`, then the main screen.
        let screens = NSScreen.screens
        for s in screens where s.frame.size.width == screenFrame.size.width && s.frame.size.height == screenFrame.size.height {
            return s.backingScaleFactor
        }
        if let s = self.screen { return s.backingScaleFactor }
        if let first = screens.first { return first.backingScaleFactor }
        return 1.0
    }
    public var isSheet: Bool { return sheetParent != nil }
    @objc(setHasShadow:) public func setHasShadow(_ h: Bool) { hasShadow = h }
    @objc(setLevel:) public func setLevel(_ l: Int) { level = l }
    @objc(setStyleMask:) public func setStyleMask(_ m: Int) { styleMask = m }
    @objc(setReleasedWhenClosed:) public func setReleasedWhenClosed(_ r: Bool) { isReleasedWhenClosed = r }
    @objc(setCollectionBehavior:) public func setCollectionBehavior(_ b: Int) {}
    public var contentMinSize: CGSize { get { return _p18ContentMinSize } set { _p18ContentMinSize = newValue } }
    public var contentMaxSize: CGSize { get { return _p18ContentMaxSize } set { _p18ContentMaxSize = newValue } }
    public var minSize: CGSize { get { return _p18ContentMinSize } set { _p18ContentMinSize = newValue } }
    public var maxSize: CGSize { get { return _p18ContentMaxSize } set { _p18ContentMaxSize = newValue } }
    @objc(setContentMinSize:) public func setContentMinSize(_ s: CGSize) { _p18ContentMinSize = s }
    @objc(setContentMaxSize:) public func setContentMaxSize(_ s: CGSize) { _p18ContentMaxSize = s }
    @objc(setFrameAutosaveName:) public func setFrameAutosaveName(_ n: String) -> Bool { return true }
    public var toolbar: NSToolbar? {
        get { return _p18Toolbar }
        set { _p18Toolbar = newValue }
    }
    @objc(setToolbar:) public func setToolbar(_ t: NSToolbar?) { _p18Toolbar = t }
    public var titlebarSeparatorStyle: Int { get { return 0 } set { } }
    public var toolbarStyle: Int { get { return 0 } set { } }
}

private var _p18SheetsKey: UInt8 = 0
private var _p18SheetCompKey: UInt8 = 0
private var _p18SavedFrameKey: UInt8 = 0
private var _p18MinSizeKey: UInt8 = 0
private var _p18MaxSizeKey: UInt8 = 0
private var _p18ToolbarKey: UInt8 = 0

private var _p18AssocStore: [String: Any] = [:]

extension NSWindow {
    var _p18Sheets: [NSWindow] {
        get { return _p18AssocStore["sheets-\(windowNumber)"] as? [NSWindow] ?? [] }
        set { _p18AssocStore["sheets-\(windowNumber)"] = newValue }
    }
    var _p18SheetCompletion: ((Int) -> Void)? {
        get { return _p18AssocStore["sheetComp-\(windowNumber)"] as? (Int) -> Void }
        set { _p18AssocStore["sheetComp-\(windowNumber)"] = newValue }
    }
    var _p18SavedFrame: CGRect? {
        get { return _p18AssocStore["savedFrame-\(windowNumber)"] as? CGRect }
        set { _p18AssocStore["savedFrame-\(windowNumber)"] = newValue }
    }
    var _p18ContentMinSize: CGSize {
        get { return _p18AssocStore["minSize-\(windowNumber)"] as? CGSize ?? .zero }
        set { _p18AssocStore["minSize-\(windowNumber)"] = newValue }
    }
    var _p18ContentMaxSize: CGSize {
        get { return _p18AssocStore["maxSize-\(windowNumber)"] as? CGSize ?? .zero }
        set { _p18AssocStore["maxSize-\(windowNumber)"] = newValue }
    }
    var _p18Toolbar: NSToolbar? {
        get { return _p18AssocStore["toolbar-\(windowNumber)"] as? NSToolbar }
        set { _p18AssocStore["toolbar-\(windowNumber)"] = newValue }
    }
}

extension NSWindow {
    public var sheetParent: NSWindow? {
        get { return _p18AssocStore["sheetParent-\(windowNumber)"] as? NSWindow }
        set { _p18AssocStore["sheetParent-\(windowNumber)"] = newValue }
    }
}

// =====================================================================
// NSView additions: tracking areas, layout guides, key view loop
// =====================================================================

extension NSResponder {
    public var menu: NSMenu? {
        get { return _p18AssocStore["menu-\(ObjectIdentifier(self).hashValue)"] as? NSMenu }
        set { _p18AssocStore["menu-\(ObjectIdentifier(self).hashValue)"] = newValue }
    }
}

extension NSView {
    public func _p18RoleRaw() -> String? {
        return _p18AssocStore["axRole-\(ObjectIdentifier(self).hashValue)"] as? String
    }
    public func addTrackingArea(_ area: NSTrackingArea) {
        var list = _p18AssocStore["tracking-\(ObjectIdentifier(self).hashValue)"] as? [NSTrackingArea] ?? []
        list.append(area)
        _p18AssocStore["tracking-\(ObjectIdentifier(self).hashValue)"] = list
    }
    public func removeTrackingArea(_ area: NSTrackingArea) {
        var list = _p18AssocStore["tracking-\(ObjectIdentifier(self).hashValue)"] as? [NSTrackingArea] ?? []
        list.removeAll { $0 === area }
        _p18AssocStore["tracking-\(ObjectIdentifier(self).hashValue)"] = list
    }
    public var trackingAreas: [NSTrackingArea] {
        return _p18AssocStore["tracking-\(ObjectIdentifier(self).hashValue)"] as? [NSTrackingArea] ?? []
    }
    public func updateTrackingAreas() {}
    public func addLayoutGuide(_ guide: NSLayoutGuide) {
        guide._attach(to: self)
        var list = _p18AssocStore["guides-\(ObjectIdentifier(self).hashValue)"] as? [NSLayoutGuide] ?? []
        list.append(guide)
        _p18AssocStore["guides-\(ObjectIdentifier(self).hashValue)"] = list
    }
    public func removeLayoutGuide(_ guide: NSLayoutGuide) {
        var list = _p18AssocStore["guides-\(ObjectIdentifier(self).hashValue)"] as? [NSLayoutGuide] ?? []
        list.removeAll { $0 === guide }
        _p18AssocStore["guides-\(ObjectIdentifier(self).hashValue)"] = list
    }
    public var layoutGuides: [NSLayoutGuide] {
        return _p18AssocStore["guides-\(ObjectIdentifier(self).hashValue)"] as? [NSLayoutGuide] ?? []
    }
    public var nextKeyView: NSView? {
        get { return _p18AssocStore["nextKey-\(ObjectIdentifier(self).hashValue)"] as? NSView }
        set { _p18AssocStore["nextKey-\(ObjectIdentifier(self).hashValue)"] = newValue }
    }
    public var previousKeyView: NSView? { return nil }
    public var enclosingScrollView: NSScrollView? {
        var v: NSView? = superview
        while let cur = v { if let s = cur as? NSScrollView { return s }; v = cur.superview }
        return nil
    }
    public func setKeyboardFocusRingNeedsDisplay(_ rect: CGRect) {}
    public func setAccessibilityLabel(_ label: String?) {
        _p18AssocStore["axLabel-\(ObjectIdentifier(self).hashValue)"] = label
    }
    public func accessibilityLabel() -> String? {
        return _p18AssocStore["axLabel-\(ObjectIdentifier(self).hashValue)"] as? String
    }
    public func setAccessibilityRole(_ role: String?) {
        _p18AssocStore["axRole-\(ObjectIdentifier(self).hashValue)"] = role
    }
    public func setAccessibilityIdentifier(_ id: String?) {
        _p18AssocStore["axID-\(ObjectIdentifier(self).hashValue)"] = id
    }
    public var accessibilityEnabled: Bool { get { return true } set { } }
}

extension NSStackView {
    public func _p18StackIntrinsicSize() -> CGSize {
        var total: CGFloat = 0
        var maxCross: CGFloat = 0
        for v in subviews {
            let s = v._p18IntrinsicSize()
            if orientation == 0 {
                total += s.width
                maxCross = max(maxCross, s.height)
            } else {
                total += s.height
                maxCross = max(maxCross, s.width)
            }
        }
        total += spacing * CGFloat(max(0, subviews.count - 1))
        if orientation == 0 { return CGSize(width: total + edgeInsets.leading + edgeInsets.trailing, height: maxCross + edgeInsets.top + edgeInsets.bottom) }
        return CGSize(width: maxCross + edgeInsets.leading + edgeInsets.trailing, height: total + edgeInsets.top + edgeInsets.bottom)
    }
}

// P1.0: ObjC-selector entry points for NSStatusBar/NSStatusItem, in extensions
// so the classes' existing Swift vtable layouts stay ABI-compatible.
extension NSStatusBar {
    @objc(systemStatusBar) public class func systemStatusBar() -> NSStatusBar { return system() }
    @objc(statusItemWithLength:) public func statusItemWithLength(_ length: CGFloat) -> NSStatusItem { return statusItem(withLength: length) }
}
extension NSStatusItem {
    @objc(setLength:) public func setLengthObjc(_ l: CGFloat) { length = l; _dwStatusItemSync(self) }
    @objc(setVisible:) public func setVisibleObjc(_ v: Bool) { visible = v; _dwStatusItemSync(self) }
    @objc(setEnabled:) public func setEnabledObjc(_ e: Bool) { isEnabled = e }
    @objc(setMenu:) public func setMenuObjc(_ m: NSMenu?) { menu = m; _dwStatusItemSync(self) }
    @objc(setToolTip:) public func setToolTipObjc(_ t: String?) { toolTip = t }
    @objc(setButton:) public func setButtonObjc(_ b: NSStatusBarButton?) { button = b; _dwStatusItemSync(self) }
    @objc(button) public func buttonValue() -> NSStatusBarButton? { return button }
    @objc(popUpMenu:) public func popUpMenuObjc(_ menu: NSMenu) {}
    @objc(sendActionOn:) public func sendActionObjc(on mask: Int) -> Int { return 1 }
    @objc(setTarget:) public func setTarget(_ t: AnyObject?) { target = t }
    @objc(setAction:) public func setAction(_ a: String?) { action = a }
    @objc(setDoubleAction:) public func setDoubleAction(_ a: String?) { doubleAction = a }
    @objc(setBehavior:) public func setBehavior(_ b: Int) { _dwBehaviorValue[_dwKey] = b }
    @objc(behavior) public func behaviorGet() -> Int { return _dwBehaviorValue[_dwKey] ?? 0 }
    @objc(setAutosaveName:) public func setAutosaveName(_ n: String?) { _dwAutosaveNameValue[_dwKey] = n }
    @objc(autosaveName) public func autosaveNameGet() -> String? { return _dwAutosaveNameValue[_dwKey] }
}
private extension NSStatusItem {
    var _dwKey: UInt { return UInt(bitPattern: UnsafeRawPointer(Unmanaged.passUnretained(self).toOpaque())) }
}

// P1.1: NSDocumentController.openDocument(withContentsOf:display:) kept in an
// extension so the NSDocumentController class vtable / ABI stays unchanged
// for prebuilt clients.
extension NSDocumentController {
    /// Open a specific file URL as a document; returns it (or nil when the
    /// file cannot be read).
    @discardableResult
    public func openDocument(withContentsOf url: URL, display displayDocument: Bool) -> NSDocument? {
        if let existing = document(for: url) { return existing }
        let d: NSDocument = NSDocument()
        d.fileURL = url
        d.displayName = url.lastPathComponent
        d.fileType = url.pathExtension
        do { try d.read(from: url, ofType: url.pathExtension) } catch { return nil }
        addDocument(d)
        if !recentDocumentURLs.contains(url) { recentDocumentURLs.insert(url, at: 0) }
        if displayDocument { d.makeWindowControllers(); d.showWindows() }
        return d
    }
}


// ---- P2.1: TIFF writer/reader + JPEG encode for NSBitmapImageRep -----------

private func _p18LE16(_ v: Int) -> [UInt8] { return [UInt8(v & 255), UInt8((v >> 8) & 255)] }
private func _p18LE32(_ v: Int) -> [UInt8] { return [UInt8(v & 255), UInt8((v >> 8) & 255), UInt8((v >> 16) & 255), UInt8((v >> 24) & 255)] }

/// Uncompressed baseline TIFF, little-endian, RGBA (samples=4) or RGB (samples=3).
func _p18TIFFEncode(_ rgba: [UInt8], _ w: Int, _ h: Int, samples: Int) -> [UInt8] {
    let spp = samples == 3 ? 3 : 4
    var pixels = [UInt8](repeating: 0, count: w * h * spp)
    for i in 0..<(w * h) {
        let s = i * 4
        let d = i * spp
        if s + 3 < rgba.count {
            pixels[d] = rgba[s]; pixels[d + 1] = rgba[s + 1]; pixels[d + 2] = rgba[s + 2]
            if spp == 4 { pixels[d + 3] = rgba[s + 3] }
        }
    }
    let dataOffset = 8
    let entries = 10
    let ifdOffset = dataOffset + pixels.count
    let ifdSize = 2 + entries * 12 + 4
    var out: [UInt8] = []
    out.reserveCapacity(ifdOffset + ifdSize)
    out += [0x49, 0x49, 0x2A, 0x00]
    out += _p18LE32(ifdOffset)
    out += pixels
    out += _p18LE16(entries)
    func entry(_ tag: Int, _ type: Int, _ count: Int, _ value: Int) {
        out += _p18LE16(tag); out += _p18LE16(type); out += _p18LE32(count); out += _p18LE32(value)
    }
    entry(256, 4, 1, w)               // ImageWidth
    entry(257, 4, 1, h)               // ImageLength
    // BitsPerSample: 3 or 4 SHORTs — must be stored out of line when count > 2;
    // simplify: use type 4 (LONG) per sample? Baseline readers accept SHORT[4].
    // Store the array right after the IFD.
    let bpsCount = spp
    let bpsOffset = ifdOffset + ifdSize
    let bpsBytes = spp * 2
    entry(258, 3, bpsCount, bpsOffset) // BitsPerSample -> out of line
    entry(259, 3, 1, 1)               // Compression = none
    entry(262, 3, 1, 2)               // PhotometricInterpretation = RGB
    entry(273, 4, 1, dataOffset)      // StripOffsets
    entry(277, 3, 1, spp)             // SamplesPerPixel
    entry(278, 4, 1, h)               // RowsPerStrip
    entry(279, 4, 1, pixels.count)    // StripByteCounts
    entry(284, 3, 1, 1)               // PlanarConfiguration = chunky
    // ExtraSamples (tag 338) for alpha: not counted in `entries`; add a second
    // minimal pass is avoided by putting alpha info into SamplesPerPixel only.
    out += _p18LE32(0)                // next IFD
    for _ in 0..<spp { out += _p18LE16(8) } // BitsPerSample values (8,8,8[,8])
    _ = bpsBytes
    return out
}

/// Decode uncompressed baseline TIFF (II or MM) RGB/RGBA strips → RGBA.
func _p18TIFFDecode(_ bytes: [UInt8]) -> (w: Int, h: Int, samples: Int, rgba: [UInt8])? {
    if bytes.count < 8 { return nil }
    let little = bytes[0] == 0x49
    func u16(_ o: Int) -> Int { return little ? (Int(bytes[o]) | (Int(bytes[o + 1]) << 8)) : ((Int(bytes[o]) << 8) | Int(bytes[o + 1])) }
    func u32(_ o: Int) -> Int { return little ? (Int(bytes[o]) | (Int(bytes[o + 1]) << 8) | (Int(bytes[o + 2]) << 16) | (Int(bytes[o + 3]) << 24)) : ((Int(bytes[o]) << 24) | (Int(bytes[o + 1]) << 16) | (Int(bytes[o + 2]) << 8) | Int(bytes[o + 3])) }
    let ifd = u32(4)
    if ifd + 2 > bytes.count { return nil }
    let n = u16(ifd)
    var w = 0, h = 0, spp = 4, comp = 1, photo = 2, stripOff = 0, stripLen = 0, bps = 8
    for i in 0..<n {
        let e = ifd + 2 + i * 12
        if e + 12 > bytes.count { break }
        let tag = u16(e), type = u16(e + 2), count = u32(e + 4)
        var val = u32(e + 8)
        if type == 3 && count == 1 { val = u16(e + 8) }
        if type == 3 && count > 2 { val = u32(e + 8) }
        switch tag {
        case 256: w = val
        case 257: h = val
        case 258: bps = (type == 3 && count > 2) ? u16(val) : val
        case 259: comp = val
        case 262: photo = val
        case 273: stripOff = val
        case 277: spp = val
        case 279: stripLen = val
        default: break
        }
    }
    if w <= 0 || h <= 0 || comp != 1 || bps != 8 || (photo != 2 && photo != 1) { return nil }
    if spp != 3 && spp != 4 && spp != 1 { return nil }
    if stripLen == 0 { stripLen = w * h * spp }
    if stripOff < 0 || stripOff + stripLen > bytes.count { return nil }
    var rgba = [UInt8](repeating: 255, count: w * h * 4)
    for i in 0..<(w * h) {
        let s = stripOff + i * spp
        let d = i * 4
        if s + spp > bytes.count { break }
        if spp == 1 {
            rgba[d] = bytes[s]; rgba[d + 1] = bytes[s]; rgba[d + 2] = bytes[s]; rgba[d + 3] = 255
        } else {
            rgba[d] = bytes[s]; rgba[d + 1] = bytes[s + 1]; rgba[d + 2] = bytes[s + 2]
            rgba[d + 3] = spp == 4 ? bytes[s + 3] : 255
        }
    }
    return (w, h, spp == 3 ? 3 : 4, rgba)
}

@_silgen_name("_dlopen")
private func _p18Dlopen(_ path: UnsafePointer<CChar>?, _ mode: Int32) -> UnsafeMutableRawPointer?
@_silgen_name("_dlsym")
private func _p18Dlsym(_ h: UnsafeMutableRawPointer?, _ name: UnsafePointer<CChar>?) -> UnsafeMutableRawPointer?

/// JPEG encode through the ImageIO C helper (`dw_jpeg_encode_rgba` in
/// libImageIO, which uses the host libjpeg when present).
func _p18JPEGEncode(_ rgba: [UInt8], _ w: Int, _ h: Int) -> Data? {
    typealias EncodeFn = @convention(c) (UnsafePointer<UInt8>?, Int32, Int32, Int32, UnsafeMutablePointer<Int32>?) -> UnsafeMutablePointer<UInt8>?
    guard let lib = _p18Dlopen("libImageIO.dylib", 2) else { return nil }
    guard let sym = _p18Dlsym(lib, "dw_jpeg_encode_rgba") else { return nil }
    let fn = unsafeBitCast(sym, to: EncodeFn.self)
    var n: Int32 = 0
    let ptr = rgba.withUnsafeBufferPointer { buf in fn(buf.baseAddress, Int32(w), Int32(h), 85, &n) }
    guard let p = ptr, n > 0 else { return nil }
    let d = Data(bytes: p, count: Int(n))
    return d
}
