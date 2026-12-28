// P28.3: AVFoundation core path — AVURLAsset / AVPlayerItem / AVPlayer.
// State lives in a side table keyed by object identity.
import Foundation

private var _avStore: [ObjectIdentifier: [String: Any]] = [:]
private func av(_ o: AnyObject) -> [String: Any] { return _avStore[ObjectIdentifier(o)] ?? [:] }
private func avset(_ o: AnyObject, _ k: String, _ v: Any) {
    var d = _avStore[ObjectIdentifier(o)] ?? [:]
    d[k] = v
    _avStore[ObjectIdentifier(o)] = d
}

@objc(AVURLAsset)
public class AVURLAsset: NSObject {
    public var URL: URL {
        get { return (av(self)["url"] as? URL) ?? Foundation.URL(fileURLWithPath: "/") }
        set { avset(self, "url", newValue) }
    }
    @objc public var duration: Double {
        get { return (av(self)["dur"] as? Double) ?? 0 }
        set { avset(self, "dur", newValue) }
    }
    public var tracks: [Any] {
        get { return (av(self)["tracks"] as? [Any]) ?? [] }
        set { avset(self, "tracks", newValue) }
    }
    public init(url URL: URL, options: [String: Any]? = nil) {
        super.init()
        self.URL = URL
    }
    @objc public convenience init(URL url: NSURL) {
        self.init(url: Foundation.URL(url))
    }
    @objc(URLAssetWithURL:options:)
    public class func URLAssetWithURL(_ url: NSURL, options: NSDictionary?) -> AVURLAsset {
        return AVURLAsset(url: Foundation.URL(url))
    }
    @objc public var playable: Bool { return true }
    @objc(isPlayable) public func isPlayableObjC() -> Bool { return true }
    @objc public var hasProtectedContent: Bool { return false }
}

@objc(AVPlayerItem)
public class AVPlayerItem: NSObject {
    public var asset: AVURLAsset {
        get { return (av(self)["asset"] as? AVURLAsset) ?? AVURLAsset(url: Foundation.URL(fileURLWithPath: "/")) }
        set { avset(self, "asset", newValue) }
    }
    @objc public var status: Int {
        get { return (av(self)["status"] as? Int) ?? 1 }
        set { avset(self, "status", newValue) }
    }
    @objc public var duration: Double { return asset.duration }
    public init(asset: AVURLAsset) {
        super.init()
        self.asset = asset
    }
    public init(url: URL) {
        super.init()
        self.asset = AVURLAsset(url: url)
    }
    @objc(playerItemWithURL:)
    public class func playerItemWithURL(_ url: NSURL) -> AVPlayerItem {
        return AVPlayerItem(url: Foundation.URL(url))
    }
    @objc(playerItemWithAsset:)
    public class func playerItemWithAsset(_ asset: AVURLAsset) -> AVPlayerItem {
        return AVPlayerItem(asset: asset)
    }
}

@objc(AVPlayer)
public class AVPlayer: NSObject {
    @objc public var rate: Float {
        get { return (av(self)["rate"] as? Float) ?? 0 }
        set { avset(self, "rate", newValue) }
    }
    public var currentItem: AVPlayerItem? {
        get { return av(self)["item"] as? AVPlayerItem }
        set { avset(self, "item", newValue as Any) }
    }
    @objc public var currentTime: Double {
        get { return (av(self)["time"] as? Double) ?? 0 }
        set { avset(self, "time", newValue) }
    }
    @objc public var status: Int {
        get { return (av(self)["status"] as? Int) ?? 1 }
        set { avset(self, "status", newValue) }
    }
    @objc public var volume: Float {
        get { return (av(self)["vol"] as? Float) ?? 1 }
        set { avset(self, "vol", newValue) }
    }
    @objc public var muted: Bool {
        get { return (av(self)["muted"] as? Bool) ?? false }
        set { avset(self, "muted", newValue) }
    }
    public init(playerItem item: AVPlayerItem?) {
        super.init()
        self.currentItem = item
    }
    public init(url URL: URL) {
        super.init()
        self.currentItem = AVPlayerItem(url: URL)
    }
    @objc(playerWithURL:)
    public class func playerWithURL(_ url: NSURL) -> AVPlayer {
        return AVPlayer(url: Foundation.URL(url))
    }
    @objc(playerWithPlayerItem:)
    public class func playerWithPlayerItem(_ item: AVPlayerItem?) -> AVPlayer {
        return AVPlayer(playerItem: item)
    }
    @objc public func play() { rate = 1 }
    @objc public func pause() { rate = 0 }
    public func seek(to time: Double) { currentTime = time }
    @objc public var timeControlStatus: Int { return rate > 0 ? 1 : 0 }
    @objc public var actionAtItemEnd: Int = 1
}
