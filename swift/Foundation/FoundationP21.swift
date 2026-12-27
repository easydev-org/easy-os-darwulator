// =====================================================================
// P21 — Foundation system services: NSDistributedNotificationCenter,
// NSAppleEventManager, NSBundle .app layout helpers, NSProcessInfo extras.
// =====================================================================

// ---- NSDistributedNotificationCenter -------------------------------------

@objc(NSDistributedNotificationCenter)
public class NSDistributedNotificationCenter: NSObject {
    private static let _default: NSDistributedNotificationCenter? = NSDistributedNotificationCenter()
    private struct Entry {
        weak var owner: AnyObject?
        let name: String?
        let objectName: String?
        let selector: String?
        let block: ((NSNotification) -> Void)?
    }
    private var _entries: [Entry] = []
    public var suspended: Bool = false
    private var _pending: [(String, String?, NSDictionary?)] = []
    public var deliverImmediately: Bool = false

    public class func defaultCenter() -> NSDistributedNotificationCenter { return _default! }
    public override init() { super.init() }

    @objc(addObserver:selector:name:object:suspensionBehavior:)
    public func addObserver(_ observer: NSObject, selector aSelector: UnsafePointer<CChar>?, name aName: NSString?, object anObject: NSString?, suspensionBehavior: Int) {
        let sel = aSelector.map { String(cString: $0) }
        let nm = aName.map { String(cString: $0.utf8String!) }
        let obj = anObject.map { String(cString: $0.utf8String!) }
        _entries.append(Entry(owner: observer, name: nm, objectName: obj, selector: sel, block: nil))
    }
    public func addObserver(_ observer: NSObject, selector aSelector: String?, name: String?, object: String?) {
        _entries.append(Entry(owner: observer, name: name, objectName: object, selector: aSelector, block: nil))
    }
    public func addObserver(forName name: String?, object obj: String?, queue: NSOperationQueue? = nil, using block: @escaping (NSNotification) -> Void) -> NSObject {
        _entries.append(Entry(owner: nil, name: name, objectName: obj, selector: nil, block: block))
        return NSObject()
    }
    public func removeObserver(_ observer: NSObject) {
        _entries.removeAll { $0.owner === observer }
    }
    public func removeObserver(_ observer: NSObject, name: String?, object: String?) {
        _entries.removeAll { $0.owner === observer && (name == nil || $0.name == name) }
    }
    @objc(postNotificationName:object:userInfo:deliverImmediately:)
    public func postNotificationName(_ name: NSString, object: NSString?, userInfo: NSDictionary?, deliverImmediately: Bool) {
        let nm = String(cString: name.utf8String!)
        let obj = object.map { String(cString: $0.utf8String!) }
        if suspended && !deliverImmediately {
            _pending.append((nm, obj, userInfo))
            return
        }
        deliver(name: nm, object: obj, userInfo: userInfo)
    }
    public func postNotificationName(_ name: String, object: String? = nil, userInfo: NSDictionary? = nil) {
        postNotificationName(NSString(utf8String: name), object: object.map { NSString(utf8String: $0) }, userInfo: userInfo, deliverImmediately: true)
    }
    public func setSuspended(_ s: Bool) {
        suspended = s
        if !s { flush() }
    }
    public func flush() {
        let pending = _pending
        _pending = []
        for (nm, obj, ui) in pending { deliver(name: nm, object: obj, userInfo: ui) }
    }
    private func deliver(name: String, object: String?, userInfo: NSDictionary?) {
        let note = NSNotification(name: NSString(utf8String: name), object: nil, userInfo: userInfo)
        for e in _entries {
            if let nm = e.name, nm != name { continue }
            if let on = e.objectName, on != (object ?? "") { continue }
            if let block = e.block { block(note); continue }
            if let sel = e.selector, let owner = e.owner {
                let op = UnsafeRawPointer(Unmanaged.passUnretained(owner).toOpaque())
                let selNul = sel + "\0"
                let notePtr = UnsafeRawPointer(Unmanaged.passUnretained(note).toOpaque())
                _ = selNul.withCString { sp in _dwDistMsg2(op, sp, notePtr) }
            }
        }
    }
    public func observerCount() -> Int { return _entries.count }
    public var pendingCount: Int { return _pending.count }
}

@_silgen_name("dw_objc_msg2")
func _dwDistMsg2(_ obj: UnsafeRawPointer?, _ sel: UnsafePointer<CChar>?, _ a0: UnsafeRawPointer?) -> UnsafeRawPointer?

// ---- NSAppleEventManager ------------------------------------------------

public struct AEEventID: RawRepresentable, Hashable {
    public var rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public init(_ raw: UInt32) { self.rawValue = raw }
}
public struct AEEventClass: RawRepresentable, Hashable {
    public var rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public init(_ raw: UInt32) { self.rawValue = raw }
}
public struct AEKeyword: RawRepresentable, Hashable {
    public var rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public init(_ raw: UInt32) { self.rawValue = raw }
}

public struct AEEventClassConstants {
    public static let kCoreEventClass = AEEventClass(0x61657674)        // 'aevt'
    public static let kInternetEventClass = AEEventClass(0x47455455)    // 'GETU'
}
public struct AEEventIDConstants {
    public static let kAEOpenApplication = AEEventID(0x6f617070)        // 'oapp'
    public static let kAEOpenDocuments = AEEventID(0x6f646f63)          // 'odoc'
    public static let kAEPrintDocuments = AEEventID(0x70646f63)         // 'pdoc'
    public static let kAEGetURL = AEEventID(0x4755524c)                 // 'GURL'
    public static let kAEReopenApplication = AEEventID(0x72617070)      // 'rapp'
    public static let kAEQuitApplication = AEEventID(0x71756974)        // 'quit'
}
public struct AEKeywordConstants {
    public static let keyDirectObject = AEKeyword(0x2d2d2d2d)           // '----'
    public static let keyEventParamDirectObject = AEKeyword(0x2d2d2d2d)
}

public final class NSAppleEventDescriptor: NSObject {
    public enum DescriptorType: Int {
        case null = 0, boolean = 1, integer = 2, string = 3, fileURL = 4, list = 5, processSerialNumber = 6
    }
    public var descriptorType: DescriptorType
    public var stringValue: String?
    public var integerValue: Int?
    public var booleanValue: Bool { return false }
    public var items: [NSAppleEventDescriptor] = []
    public var url: URL?
    public init(type: DescriptorType) { self.descriptorType = type; super.init() }
    public class func null() -> NSAppleEventDescriptor { return NSAppleEventDescriptor(type: .null) }
    public class func descriptor(withString s: String) -> NSAppleEventDescriptor {
        let d = NSAppleEventDescriptor(type: .string); d.stringValue = s; return d
    }
    public class func descriptor(withURL u: URL) -> NSAppleEventDescriptor {
        let d = NSAppleEventDescriptor(type: .fileURL); d.url = u; d.stringValue = u.absoluteString; return d
    }
    public class func listDescriptor() -> NSAppleEventDescriptor { return NSAppleEventDescriptor(type: .list) }
    public class func descriptor(withInt32 v: Int32) -> NSAppleEventDescriptor {
        let d = NSAppleEventDescriptor(type: .integer); d.integerValue = Int(v); return d
    }
    public var numberOfItems: Int { return items.count }
    public func numberOfItemsValue() -> Int { return items.count }
    public func atIndex(_ i: Int) -> NSAppleEventDescriptor? { return i >= 1 && i <= items.count ? items[i - 1] : nil }
    public func insert(_ d: NSAppleEventDescriptor, atIndex i: Int) {
        if i <= 1 { items.insert(d, at: 0) }
        else if i > items.count { items.append(d) }
        else { items.insert(d, at: i - 1) }
    }
    public func descriptorForKeyword(_ kw: AEKeyword) -> NSAppleEventDescriptor? { return items.first }
    public var count: Int { return items.count }
}

public final class NSAppleEventManager: NSObject {
    private static let _shared: NSAppleEventManager? = NSAppleEventManager()
    private struct Handler {
        weak var target: AnyObject?
        weak var handlerObj: AnyObject?
        let selector: String
        let cls: AEEventClass
        let id: AEEventID
    }
    private var _handlers: [Handler] = []
    public var currentAppleEvent: NSAppleEventDescriptor? = nil
    public var currentReplyAppleEvent: NSAppleEventDescriptor? = nil
    public var dispatched: [(UInt32, UInt32, String)] = []

    public class func sharedAppleEventManager() -> NSAppleEventManager { return _shared! }
    public override init() { super.init() }

    @objc(setEventHandler:andSelector:forEventClass:andEventID:)
    public func setEventHandler(_ handler: NSObject, andSelector handleSelector: UnsafePointer<CChar>?, forEventClass eventClass: UInt32, andEventID eventID: UInt32) {
        let sel = handleSelector.map { String(cString: $0) } ?? ""
        _handlers.append(Handler(target: handler, handlerObj: handler, selector: sel, cls: AEEventClass(eventClass), id: AEEventID(eventID)))
    }
    public func setEventHandler(_ handler: NSObject, andSelector handleSelector: String, forEventClass eventClass: AEEventClass, andEventID eventID: AEEventID) {
        _handlers.append(Handler(target: handler, handlerObj: handler, selector: handleSelector, cls: eventClass, id: eventID))
    }
    public func removeEventHandler(forEventClass eventClass: AEEventClass, andEventID eventID: AEEventID) {
        _handlers.removeAll { $0.cls == eventClass && $0.id == eventID }
    }
    public func handlerCount() -> Int { return _handlers.count }

    /// Dispatch a synthetic Apple event to the registered handler. Returns the
    /// handler's return object (or nil if unhandled).
    @discardableResult
    public func dispatchEvent(eventClass: AEEventClass, eventID: AEEventID, event: NSAppleEventDescriptor) -> AnyObject? {
        currentAppleEvent = event
        dispatched.append((eventClass.rawValue, eventID.rawValue, event.stringValue ?? ""))
        guard let h = _handlers.last(where: { $0.cls == eventClass && $0.id == eventID }) else { return nil }
        let target = h.handlerObj ?? h.target
        guard let target else { return nil }
        let raw = UnsafeRawPointer(Unmanaged.passUnretained(target).toOpaque())
        let evRaw = UnsafeRawPointer(Unmanaged.passUnretained(event).toOpaque())
        var out: UnsafeRawPointer? = nil
        h.selector.withCString { sp in
            let sel = h.selector + "\0"
            sel.withCString { p in
                out = _dwAppleEventMsg2(raw, p, evRaw)
            }
            _ = sp
        }
        return out.map { Unmanaged<AnyObject>.fromOpaque($0).takeUnretainedValue() }
    }
}

@_silgen_name("dw_objc_msg2")
func _dwAppleEventMsg2(_ obj: UnsafeRawPointer?, _ sel: UnsafePointer<CChar>?, _ a0: UnsafeRawPointer?) -> UnsafeRawPointer?

// ---- NSAppleScript (minimal) --------------------------------------------

@objc(NSAppleScript)
public class NSAppleScript: NSObject {
    public var source: String?
    public init?(source: String) { self.source = source; super.init() }
    public func executeAndReturnError(_ error: UnsafeMutablePointer<UnsafeRawPointer?>?) -> NSAppleEventDescriptor {
        if let error { error.pointee = nil }
        return NSAppleEventDescriptor.descriptor(withString: source ?? "")
    }
}
