// P3.4 file coordination gate: NSFileCoordinator / NSFilePresenter /
// NSFileAccessIntent — presenter registration, coordinated read/write
// accessors, re-entrant (busy) conflict error 2572, item move notifications,
// intent batch access.
import Foundation

@_silgen_name("dw_coord_set_hooks") func _dwCoordSetHooksC(_ p: UnsafeMutableRawPointer?, _ r: UnsafeMutableRawPointer?, _ w: UnsafeMutableRawPointer?, _ m: UnsafeMutableRawPointer?, _ c: UnsafeMutableRawPointer?)

final class Presenter: NSObject, NSFilePresenter {
    let url: URL
    var relinquishedRead = 0
    var relinquishedWrite = 0
    var didChange = 0
    var movedTo: [String] = []
    init(_ path: String) { self.url = URL(fileURLWithPath: path) }
    var presentedItemURL: NSURL? { return NSURL.fileURLWithPath(url.path as AnyObject) }
    func installHooks() {
        let r: @convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Void = { p, _ in
            let obj = Unmanaged<Presenter>.fromOpaque(p!).takeUnretainedValue()
            obj.relinquishedRead += 1
        }
        let w: @convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Void = { p, _ in
            let obj = Unmanaged<Presenter>.fromOpaque(p!).takeUnretainedValue()
            obj.relinquishedWrite += 1
        }
        let m: @convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Void = { p, c in
            let obj = Unmanaged<Presenter>.fromOpaque(p!).takeUnretainedValue()
            if let c = c { obj.movedTo.append(String(cString: c.assumingMemoryBound(to: CChar.self))) }
        }
        let me = UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque())
        _dwCoordSetHooksC(me, unsafeBitCast(r, to: UnsafeMutableRawPointer.self), unsafeBitCast(w, to: UnsafeMutableRawPointer.self), unsafeBitCast(m, to: UnsafeMutableRawPointer.self), nil)
    }
    func relinquishPresentedItem(toReader reader: @escaping @Sendable ((@Sendable () -> Void)?) -> Void) {
        relinquishedRead += 1
        reader(nil)
    }
    func relinquishPresentedItem(toWriter writer: @escaping @Sendable ((@Sendable () -> Void)?) -> Void) {
        relinquishedWrite += 1
        writer(nil)
    }
    func presentedItemDidChange() { didChange += 1 }
    func presentedItemDidMove(to newURL: URL) { movedTo.append(newURL.path) }
}

@_silgen_name("dw_coord_paths") func _dwCoordPaths() -> Int32
@_silgen_name("dw_coord_debug") func _dwCoordDebug() -> Int32
@main
struct CoordProbe {
    static func main() {
        let p = Presenter("/tmp/dw-coord/doc.txt")
        p.installHooks()
        NSFileCoordinator.addFilePresenter(p)
        let pres = NSFileCoordinator.filePresenters
        let nreg = _dwCoordPaths()
        print("coord=registered=\(pres.count >= 1) same=\(pres.contains { ($0 as AnyObject) === (p as AnyObject) }) n=\(nreg)")

        // coordinated read: presenter relinquished, accessor got the URL
        let c = NSFileCoordinator()
        var readURL = ""
        var err: NSError? = nil
        c.coordinate(readingItemAt: URL(fileURLWithPath: "/tmp/dw-coord/doc.txt"), options: [], error: &err) { u in
            readURL = u.path
        }
        print("coord=read=\(readURL) err=\(err == nil) relinqRead=\(p.relinquishedRead)")

        // coordinated write
        var writeURL = ""
        c.coordinate(writingItemAt: URL(fileURLWithPath: "/tmp/dw-coord/doc.txt"), options: .forReplacing, error: &err) { u in
            writeURL = u.path
        }
        print("coord=write=\(writeURL) err=\(err == nil) relinqWrite=\(p.relinquishedWrite)")

        // re-entrant: while inside an accessor, a second coordinator for the
        // same URL fails with the "file busy" error 2572.
        var innerErr: NSError? = nil
        var innerRan = false
        c.coordinate(writingItemAt: URL(fileURLWithPath: "/tmp/dw-coord/doc.txt"), options: .forDeleting, error: &err) { _ in
            let c2 = NSFileCoordinator()
            c2.coordinate(writingItemAt: URL(fileURLWithPath: "/tmp/dw-coord/doc.txt"), options: .forDeleting, error: &innerErr) { _ in
                innerRan = true
            }
        }
        print("coord=busy=\(innerErr?.code ?? -1) innerRan=\(innerRan) outerErr=\(err == nil)")

        // after the accessor returns the URL is free again
        var againRan = false
        c.coordinate(readingItemAt: URL(fileURLWithPath: "/tmp/dw-coord/doc.txt"), options: [], error: &err) { _ in againRan = true }
        print("coord=free=\(againRan)")

        // move notifications: after the move the presenter's URL is the new one;
        // coordinate(item:didMoveTo:) delivers presentedItemDidMove(to:).
        c.item(at: URL(fileURLWithPath: "/tmp/dw-coord/doc.txt"), willMoveTo: URL(fileURLWithPath: "/tmp/dw-coord/new.txt"))
        c.item(at: URL(fileURLWithPath: "/tmp/dw-coord/doc.txt"), didMoveTo: URL(fileURLWithPath: "/tmp/dw-coord/new.txt"))
        print("coord=move=moved=\(p.movedTo.count) path=\(p.movedTo.last ?? "")")
        // presenters matching by directory prefix get coordinated too
        let dirP = Presenter("/tmp/dw-coord")
        dirP.installHooks()
        NSFileCoordinator.addFilePresenter(dirP)
        var dirRan = false
        c.coordinate(readingItemAt: URL(fileURLWithPath: "/tmp/dw-coord/doc.txt"), options: [], error: &err) { _ in dirRan = true }
        print("coord=dir=ran=\(dirRan) relinq=\(dirP.relinquishedRead)")
        NSFileCoordinator.removeFilePresenter(dirP)

        // intents + queue batch
        let ri = NSFileAccessIntent.readingIntent(with: URL(fileURLWithPath: "/tmp/dw-coord/doc.txt"), options: [])
        let wi = NSFileAccessIntent.writingIntent(with: URL(fileURLWithPath: "/tmp/dw-coord/doc.txt"), options: .forMerging)
        var batchErr = true
        var batchURLs = 0
        let q: OperationQueue = OperationQueue()!
        c.coordinate(with: [ri, wi], queue: q) { e in
            batchErr = e == nil
            batchURLs = 2
        }
        print("coord=intents=\(ri.url.path) \(wi.url.path) batch=\(batchErr) n=\(batchURLs)")

        // options bits are distinct
        print("coord=opts=\(NSFileCoordinator.ReadingOptions.forUploading.rawValue),\(NSFileCoordinator.WritingOptions.forReplacing.rawValue)")

        NSFileCoordinator.removeFilePresenter(p)
        print("coord=removed=\(NSFileCoordinator.filePresenters.count == 0)")
        print("COORD_PROBE_DONE")
    }
}
