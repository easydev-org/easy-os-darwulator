@_silgen_name("CFStringCreateWithCString")
func CFStringCreateWithCString(_ a: UnsafeRawPointer?, _ s: UnsafePointer<CChar>, _ e: UInt32) -> UnsafeRawPointer?
@_silgen_name("CFStringGetCStringPtr")
func CFStringGetCStringPtr(_ s: UnsafeRawPointer?, _ e: UInt32) -> UnsafePointer<CChar>?
@_silgen_name("CFStringGetLength")
func CFStringGetLength(_ s: UnsafeRawPointer?) -> Int
@_silgen_name("CFDataCreate")
func CFDataCreate(_ a: UnsafeRawPointer?, _ bytes: UnsafePointer<UInt8>?, _ len: Int) -> UnsafeRawPointer?
@_silgen_name("CFDataGetBytePtr")
func CFDataGetBytePtr(_ d: UnsafeRawPointer?) -> UnsafePointer<UInt8>?
@_silgen_name("CFDataGetLength")
func CFDataGetLength(_ d: UnsafeRawPointer?) -> Int
@_silgen_name("CFPropertyListCreateWithData")
func CFPropertyListCreateWithData(_ a: UnsafeRawPointer?, _ d: UnsafeRawPointer?, _ o: UInt64, _ f: UnsafeMutablePointer<UInt64>?, _ e: UnsafeMutableRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFPropertyListCreateData")
func CFPropertyListCreateData(_ a: UnsafeRawPointer?, _ p: UnsafeRawPointer?, _ f: UInt64, _ o: UInt64, _ e: UnsafeMutableRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFDictionaryGetValue")
func CFDictionaryGetValue(_ d: UnsafeRawPointer?, _ k: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFArrayGetCount")
func CFArrayGetCount(_ a: UnsafeRawPointer?) -> Int
@_silgen_name("CFArrayGetValueAtIndex")
func CFArrayGetValueAtIndex(_ a: UnsafeRawPointer?, _ i: Int) -> UnsafeRawPointer?
@_silgen_name("CFNumberGetValue")
func CFNumberGetValue(_ n: UnsafeRawPointer?, _ k: Int32, _ out: UnsafeMutableRawPointer?) -> Bool
@_silgen_name("CFEqual")
func CFEqual(_ a: UnsafeRawPointer?, _ b: UnsafeRawPointer?) -> Bool
@_silgen_name("CFRelease")
func CFRelease(_ p: UnsafeRawPointer?)

func S(_ p: UnsafeRawPointer?) -> String {
    guard let p, let cs = CFStringGetCStringPtr(p, 0x08000100) else { return "nil" }
    return String(cString: cs)
}

@main
struct App {
    static func main() {
        let xml = """
        <?xml version="1.0" encoding="UTF-8"?>
        <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
        <plist version="1.0">
        <dict>
            <key>name</key><string>darwulator</string>
            <key>version</key><integer>3</integer>
            <key>ratio</key><real>1.5</real>
            <key>enabled</key><true/>
            <key>items</key><array><string>a</string><string>b</string><integer>7</integer></array>
            <key>blob</key><data>aGVsbG8=</data>
        </dict>
        </plist>
        """
        let bytes = Array(xml.utf8)
        let data = CFDataCreate(nil, bytes, bytes.count)
        let root = CFPropertyListCreateWithData(nil, data, 0, nil, nil)
        let kName = CFStringCreateWithCString(nil, "name", 0x08000100)
        let kVer = CFStringCreateWithCString(nil, "version", 0x08000100)
        let kRatio = CFStringCreateWithCString(nil, "ratio", 0x08000100)
        let kEnabled = CFStringCreateWithCString(nil, "enabled", 0x08000100)
        let kItems = CFStringCreateWithCString(nil, "items", 0x08000100)
        let kBlob = CFStringCreateWithCString(nil, "blob", 0x08000100)
        let name = CFDictionaryGetValue(root, kName)
        var ver: Int64 = 0
        _ = CFNumberGetValue(CFDictionaryGetValue(root, kVer), 4, &ver)
        var ratio: Double = 0
        _ = CFNumberGetValue(CFDictionaryGetValue(root, kRatio), 6, &ratio)
        let en = CFDictionaryGetValue(root, kEnabled)
        let items = CFDictionaryGetValue(root, kItems)
        let blob = CFDictionaryGetValue(root, kBlob)
        let blobStr = String(decoding: (0..<CFDataGetLength(blob)).map { CFDataGetBytePtr(blob)![$0] }, as: UTF8.self)
        print("name=\(S(name)) ver=\(ver) ratio=\(ratio) count=\(CFArrayGetCount(items)) item0=\(S(CFArrayGetValueAtIndex(items, 0))) blob=\(blobStr) enabledIsTrue=\(en != nil)")

        // Round-trip: serialize back to XML and parse again.
        let outData = CFPropertyListCreateData(nil, root, 0, 0, nil)
        let outBytes = (0..<CFDataGetLength(outData)).map { CFDataGetBytePtr(outData)![$0] }
        let outStr = String(decoding: outBytes, as: UTF8.self)
        let containsKeys = outStr.contains("<key>name</key>") && outStr.contains("<string>darwulator</string>") && outStr.contains("<integer>3</integer>")
        let root2 = CFPropertyListCreateWithData(nil, outData, 0, nil, nil)
        print("roundtrip=\(containsKeys) eq=\(CFEqual(root, root2))")
        CFRelease(root); CFRelease(root2); CFRelease(outData); CFRelease(data)
        CFRelease(kName); CFRelease(kVer); CFRelease(kRatio); CFRelease(kEnabled); CFRelease(kItems); CFRelease(kBlob)
    }
}
