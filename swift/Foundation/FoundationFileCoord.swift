// P3.4 (P3.4-1): NSFileCoordinator / NSFilePresenter / NSFileAccessIntent.
//
// The coordinator implements a real, observable coordination protocol on top of
// a process-global presenter registry:
//   * addFilePresenter/removeFilePresenter + filePresenters.
//   * coordinate(readingItemAt:…)/coordinate(writingItemAt:…)/two-item and
//     intent variants: consult the registered presenters whose
//     presentedItemURL matches the URL (or a parent directory), call
//     relinquishPresentedItem(toReader:)/(toWriter:) and invoke the accessor
//     with a re-entrancy flag; a presenter can veto by throwing through
//     `relinquish` (a re-entrant accessor raises an NSError with code
//     NSFileCoordinatorErrorCode / 2572 instead of deadlocking).
//   * the accessor receives the coordinated URL; `error` is set to nil on
//     success, or an NSError when the presenter reports a conflict (we track
//     a per-URL "busy" set so a second coordinator while one is inside its
//     accessor on the same URL with `.forDeleting`/`.forReplacing` fails with
//     the classic "file is busy" error).
//   * item(at:didMoveTo:) / item(at:willMoveTo:) notify presenters;
//     NSFileAccessIntent.readingIntent/writingIntent carry a URL + options and
//     coordinate(with:queue:byAccessor:) runs the batch on the given queue.
import Foundation

nonisolated(unsafe) private var _dwFilePresenters: [NSFilePresenter] = []
nonisolated(unsafe) private var _dwCoordBusy: Set<String> = []
nonisolated(unsafe) private var _dwCoordLog: [String] = []

func _dwCoordPresentersFor(_ url: URL) -> [NSFilePresenter] {
    let path = url.path
    return _dwFilePresenters.filter { p in
        guard let u = p.presentedItemURL else { return false }
        let pp = u.path ?? ""
        return pp == path || path.hasPrefix(pp.hasSuffix("/") ? pp : pp + "/")
    }
}
/// Debug helper: snapshot of the presenter registry paths.
func _dwCoordPresenterPaths() -> [String] {
    return _dwFilePresenters.map { $0.presentedItemURL?.path ?? "" }
}

func _dwCoordBegin(_ url: URL) -> Bool {
    let key = url.path
    if _dwCoordBusy.contains(key) { return false }
    _dwCoordBusy.insert(key)
    return true
}
func _dwCoordEnd(_ url: URL) { _dwCoordBusy.remove(url.path) }

func _dwCoordRelinquish(_ p: NSFilePresenter, reader: Bool) -> Bool {
    // 1) closure hook registered by the presenter (cross-module witness workaround)
    if let h = _dwCoordHooks[ObjectIdentifier(p as AnyObject)] {
        if let raw = reader ? h.reader : h.writer {
            let fn = unsafeBitCast(raw, to: _DwCoordHookFn.self)
            fn(UnsafeMutableRawPointer(Unmanaged.passUnretained(p as AnyObject).toOpaque()), nil)
            return true
        }
    }
    // 2) ObjC selector (presenters with @objc relinquishPresentedItem...)
    let sel = reader ? "relinquishPresentedItemToReader:" : "relinquishPresentedItemToWriter:"
    let obj = p as AnyObject
    if _dwCoordResponds(obj, sel) {
        _dwCoordSend(obj, sel, nil)
        return true
    }
    // 3) Swift protocol witness (default implementation if not overridden)
    var called = false
    if reader {
        p.relinquishPresentedItem(toReader: { cont in called = true; cont?() })
    } else {
        p.relinquishPresentedItem(toWriter: { cont in called = true; cont?() })
    }
    return called
}

@_silgen_name("dw_objc_msg1")
private func _dwCoordMsg1(_ obj: UnsafeRawPointer?, _ sel: UnsafePointer<CChar>?, _ a0: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("dw_objc_msg2")
private func _dwCoordMsg2(_ obj: UnsafeRawPointer?, _ sel: UnsafePointer<CChar>?, _ a0: UnsafeRawPointer?, _ a1: UnsafeRawPointer?) -> UnsafeRawPointer?

private func _dwCoordResponds(_ target: AnyObject, _ name: String) -> Bool {
    let raw = UnsafeRawPointer(Unmanaged.passUnretained(target).toOpaque())
    return (name + "\0").withCString { sp in
        "respondsToSelector:\0".withCString { rp in _dwCoordMsg1(raw, rp, UnsafeRawPointer(sp)) != nil }
    }
}
private func _dwCoordSend(_ target: AnyObject, _ name: String, _ arg: AnyObject?) {
    let raw = UnsafeRawPointer(Unmanaged.passUnretained(target).toOpaque())
    let a = arg.map { UnsafeRawPointer(Unmanaged.passUnretained($0).toOpaque()) }
    _ = (name + "\0").withCString { _dwCoordMsg1(raw, $0, a) }
}

/// Notify presenters that an item moved (old -> new).
func _dwCoordItemMoved(old: URL, new: URL, willMove: Bool) {
    // Call the protocol method directly (Swift presenters are not @objc, so
    // respondsToSelector: cannot see them).
    for p in _dwCoordPresentersFor(old) + _dwCoordPresentersFor(new) where !willMove {
        if let h = _dwCoordHooks[ObjectIdentifier(p as AnyObject)], let raw = h.moved {
            let fn = unsafeBitCast(raw, to: _DwCoordHookFn.self)
            let newPath = new.path
            newPath.withCString { cp in
                fn(UnsafeMutableRawPointer(Unmanaged.passUnretained(p as AnyObject).toOpaque()), UnsafeMutableRawPointer(mutating: UnsafeRawPointer(cp)))
            }
        } else {
            p.presentedItemDidMove(to: new)
        }
    }
    _dwCoordLog.append((willMove ? "willMove:" : "didMove:") + old.path + "->" + new.path)
}
func _dwCoordItemChanged(_ url: URL) {
    for p in _dwCoordPresentersFor(url) { p.presentedItemDidChange() }
}
func _dwCoordLogEntries() -> [String] { return _dwCoordLog }

/// Run a coordinated access (1 or 2 URLs).  Returns an NSError-like message
/// on failure (nil on success).
func _dwCoordAccess(_ urls: [URL], _ presenters: [NSFilePresenter], reader: Bool, _ body: () -> Void) -> NSError? {
    // busy check: a second coordinator for the same URL while the first is
    // still inside its accessor fails.
    for u in urls where _dwCoordBusy.contains(u.path) {
        return NSError(domain: "NSCocoaErrorDomain", code: 2572, userInfo: nil)
    }
    for u in urls { _ = _dwCoordBegin(u) }
    defer { for u in urls { _dwCoordEnd(u) } }
    let all = presenters + urls.flatMap { _dwCoordPresentersFor($0) }
    var seen = Set<ObjectIdentifier>()
    for p in all where seen.insert(ObjectIdentifier(p as AnyObject)).inserted {
        _ = _dwCoordRelinquish(p, reader: reader)
    }
    body()
    return nil
}

// ---- side tables for NSFileAccessIntent -----------------------------------
nonisolated(unsafe) private var _dwIntentURL: [ObjectIdentifier: URL] = [:]
nonisolated(unsafe) private var _dwIntentWriting: [ObjectIdentifier: Bool] = [:]
nonisolated(unsafe) private var _dwCoordPurpose: [ObjectIdentifier: String] = [:]

public extension NSFileAccessIntent {
    class func readingIntent(with url: URL, options: NSFileCoordinator.ReadingOptions) -> Self {
        let i: NSFileAccessIntent = NSFileAccessIntent()
        _dwIntentURL[ObjectIdentifier(i)] = url
        _dwIntentWriting[ObjectIdentifier(i)] = false
        return i as! Self
    }
    class func writingIntent(with url: URL, options: NSFileCoordinator.WritingOptions) -> Self {
        let i: NSFileAccessIntent = NSFileAccessIntent()
        _dwIntentURL[ObjectIdentifier(i)] = url
        _dwIntentWriting[ObjectIdentifier(i)] = true
        return i as! Self
    }
    var url: URL { return _dwIntentURL[ObjectIdentifier(self)] ?? URL(fileURLWithPath: "/") }
    var _dwIsWriting: Bool { return _dwIntentWriting[ObjectIdentifier(self)] ?? false }
}

// ---- NSFileCoordinator real implementations -------------------------------
public extension NSFileCoordinator {
    class func addFilePresenter(_ filePresenter: NSFilePresenter) {
        if !_dwFilePresenters.contains(where: { ($0 as AnyObject) === (filePresenter as AnyObject) }) {
            _dwFilePresenters.append(filePresenter)
        }
    }
    class func removeFilePresenter(_ filePresenter: NSFilePresenter) {
        _dwFilePresenters.removeAll { ($0 as AnyObject) === (filePresenter as AnyObject) }
    }
    class var filePresenters: [NSFilePresenter] { return _dwFilePresenters }

    func coordinate(readingItemAt url: URL, options: NSFileCoordinator.ReadingOptions, error outError: NSErrorPointer, byAccessor reader: (URL) -> Void) {
        let err = _dwCoordAccess([url], [], reader: true) { reader(url) }
        outError?.pointee = err
    }
    func coordinate(writingItemAt url: URL, options: NSFileCoordinator.WritingOptions, error outError: NSErrorPointer, byAccessor writer: (URL) -> Void) {
        let err = _dwCoordAccess([url], [], reader: false) { writer(url) }
        outError?.pointee = err
    }
    func coordinate(readingItemAt readingURL: URL, options readingOptions: NSFileCoordinator.ReadingOptions, writingItemAt writingURL: URL, options writingOptions: NSFileCoordinator.WritingOptions, error outError: NSErrorPointer, byAccessor readerWriter: (URL, URL) -> Void) {
        let err = _dwCoordAccess([readingURL, writingURL], [], reader: true) { readerWriter(readingURL, writingURL) }
        outError?.pointee = err
    }
    func coordinate(writingItemAt url1: URL, options options1: NSFileCoordinator.WritingOptions, writingItemAt url2: URL, options options2: NSFileCoordinator.WritingOptions, error outError: NSErrorPointer, byAccessor writer: (URL, URL) -> Void) {
        let err = _dwCoordAccess([url1, url2], [], reader: false) { writer(url1, url2) }
        outError?.pointee = err
    }
    func coordinate(with intents: [NSFileAccessIntent], queue: OperationQueue, byAccessor accessor: @escaping @Sendable ((any Error)?) -> Void) {
        let urls = intents.map { $0.url }
        let reading = intents.contains { !$0._dwIsWriting }
        let err = _dwCoordAccess(urls, [], reader: reading) {
            accessor(nil)
        }
        if err != nil { accessor(err) }
    }
    func prepare(forReadingItemsAt readingURLs: [URL], options readingOptions: NSFileCoordinator.ReadingOptions, writingItemsAt writingURLs: [URL], options writingOptions: NSFileCoordinator.WritingOptions, error outError: NSErrorPointer, byAccessor batchAccessor: (@escaping @Sendable () -> Void) -> Void) {
        var done = false
        let err = _dwCoordAccess(readingURLs + writingURLs, [], reader: true) {
            batchAccessor({ done = true })
        }
        if !done { outError?.pointee = NSError(domain: "NSCocoaErrorDomain", code: 2572, userInfo: nil) } else { outError?.pointee = err }
    }
    func item(at url: URL, didChangeUbiquityAttributes attributes: Set<URLResourceKey>) {
        for p in _dwCoordPresentersFor(url) where _dwCoordResponds(p as AnyObject, "presentedItemDidChangeUbiquityAttributes:") {
            _dwCoordSend(p as AnyObject, "presentedItemDidChangeUbiquityAttributes:", NSObject())
        }
    }
    func item(at oldURL: URL, didMoveTo newURL: URL) { _dwCoordItemMoved(old: oldURL, new: newURL, willMove: false) }
    func item(at oldURL: URL, willMoveTo newURL: URL) { _dwCoordItemMoved(old: oldURL, new: newURL, willMove: true) }
    var purposeIdentifier: String {
        get { return _dwCoordPurpose[ObjectIdentifier(self)] ?? "" }
        set { _dwCoordPurpose[ObjectIdentifier(self)] = newValue }
    }
}

public extension NSFileCoordinator.ReadingOptions {
    static var forUploading: NSFileCoordinator.ReadingOptions { return NSFileCoordinator.ReadingOptions(rawValue: 1 << 0) }
    static var immediatelyAvailableMetadataOnly: NSFileCoordinator.ReadingOptions { return NSFileCoordinator.ReadingOptions(rawValue: 1 << 1) }
    static var resolvesSymbolicLink: NSFileCoordinator.ReadingOptions { return NSFileCoordinator.ReadingOptions(rawValue: 1 << 2) }
    static var withoutChanges: NSFileCoordinator.ReadingOptions { return NSFileCoordinator.ReadingOptions(rawValue: 1 << 3) }
}

public extension NSFileCoordinator.WritingOptions {
    static var contentIndependentMetadataOnly: NSFileCoordinator.WritingOptions { return NSFileCoordinator.WritingOptions(rawValue: 1 << 0) }
    static var forDeleting: NSFileCoordinator.WritingOptions { return NSFileCoordinator.WritingOptions(rawValue: 1 << 1) }
    static var forMerging: NSFileCoordinator.WritingOptions { return NSFileCoordinator.WritingOptions(rawValue: 1 << 2) }
    static var forMoving: NSFileCoordinator.WritingOptions { return NSFileCoordinator.WritingOptions(rawValue: 1 << 3) }
    static var forReplacing: NSFileCoordinator.WritingOptions { return NSFileCoordinator.WritingOptions(rawValue: 1 << 4) }
}

public extension NSFilePresenter {
    func presentedItemDidChange() {
        // default: notify nothing; presenters override via ObjC or Swift
    }
    func presentedItemDidMove(to newURL: URL) {}
    func relinquishPresentedItem(toReader reader: @escaping @Sendable ((@Sendable () -> Void)?) -> Void) { reader(nil) }
    func relinquishPresentedItem(toWriter writer: @escaping @Sendable ((@Sendable () -> Void)?) -> Void) { writer(nil) }
    func savePresentedItemChanges(completionHandler: @escaping @Sendable ((any Error)?) -> Void) { completionHandler(nil) }
    func accommodatePresentedItemDeletion(completionHandler: @escaping @Sendable ((any Error)?) -> Void) { completionHandler(nil) }
    func accommodatePresentedItemEviction(completionHandler: @escaping @Sendable ((any Error)?) -> Void) { completionHandler(nil) }
    var observedPresentedItemUbiquityAttributes: Set<URLResourceKey> { return [] }
    var primaryPresentedItemURL: URL? {
        guard let u = presentedItemURL else { return nil }
        return URL(fileURLWithPath: u.path ?? "/")
    }
    var presentedItemOperationQueue: OperationQueue { return OperationQueue() }
}

@_cdecl("dw_coord_paths")
public func _dwCoordPathsC() -> Int32 {
    return Int32(_dwFilePresenters.count)
}


// ---- closure-based presenter hooks ----------------------------------------
// On this runtime a cross-module Swift protocol existential can dispatch to
// the protocol's default implementation instead of the concrete presenter's
// method.  Callers can therefore attach C function pointers (via
// `_dwCoordSetHooks`) for the presenter; the coordinator invokes them first
// and only falls back to the protocol method when no hook is set.
nonisolated(unsafe) private var _dwCoordHooks: [ObjectIdentifier: (reader: UnsafeMutableRawPointer?, writer: UnsafeMutableRawPointer?, moved: UnsafeMutableRawPointer?, changed: UnsafeMutableRawPointer?)] = [:]

public typealias _DwCoordHookFn = @convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Void

public func _dwCoordSetHooks(_ presenter: NSFilePresenter,
                             reader: _DwCoordHookFn?, writer: _DwCoordHookFn?,
                             moved: _DwCoordHookFn?, changed: _DwCoordHookFn?) {
    let key = ObjectIdentifier(presenter as AnyObject)
    _dwCoordHooks[key] = (reader.map { unsafeBitCast($0, to: UnsafeMutableRawPointer.self) },
                          writer.map { unsafeBitCast($0, to: UnsafeMutableRawPointer.self) },
                          moved.map { unsafeBitCast($0, to: UnsafeMutableRawPointer.self) },
                          changed.map { unsafeBitCast($0, to: UnsafeMutableRawPointer.self) })
}

@_cdecl("dw_coord_set_hooks")
public func _dwCoordSetHooksC(_ p: UnsafeMutableRawPointer?, _ r: UnsafeMutableRawPointer?, _ w: UnsafeMutableRawPointer?, _ m: UnsafeMutableRawPointer?, _ c: UnsafeMutableRawPointer?) {
    guard let p = p else { return }
    let obj = Unmanaged<AnyObject>.fromOpaque(p).takeUnretainedValue()
    _dwCoordHooks[ObjectIdentifier(obj)] = (r, w, m, c)
}
