// P27.7: Foundation Apple-ABI surface client. Compiled unchanged with the Apple
// macOS 26 SDK; every Foundation symbol it references must be exported by our
// libFoundation.dylib (apple_symbol_gate.py).
import Foundation

func foundationSurface() {
    // ---- value types & formatters ----
    let date = Date(timeIntervalSince1970: 0)
    _ = date.timeIntervalSince1970
    let dec = Decimal()
    _ = dec.description
    _ = Decimal.FormatStyle.Currency(code: "USD")

    let url = URL(string: "https://example.com/a/b?x=1")!
    _ = url.absoluteString
    _ = URL.FormatStyle()

    let data = Data([1, 2, 3])
    _ = data.count
    _ = NSData(bytes: [1, 2, 3], length: 3).length
    _ = NSData.Base64EncodingOptions.lineLength64Characters
    _ = NSData.CompressionAlgorithm.lz4

    let str = NSString(string: "hello")
    _ = str.length
    _ = NSString.CompareOptions.caseInsensitive
    _ = NSString.EnumerationOptions.byLines

    // ---- collections ----
    let arr = NSMutableArray()
    arr.add("a")
    _ = arr.count
    _ = arr.object(at: 0)
    let dict = NSMutableDictionary()
    dict.setObject("v", forKey: NSString(string: "k"))
    _ = dict.object(forKey: NSString(string: "k"))
    _ = dict.allKeys
    let set = NSMutableSet()
    set.add("x")
    _ = set.count
    _ = NSSet().allObjects

    // ---- errors & formatting ----
    _ = CocoaError.Code.fileNoSuchFile
    _ = CocoaError.Code.fileReadNoSuchFile
    _ = URLError.Code.badURL
    _ = URLError.Code.cancelled
    _ = POSIXErrorCode(rawValue: 2)
    _ = ByteCountFormatter.string(fromByteCount: 1024, countStyle: .file)
    _ = ByteCountFormatter.CountStyle.file
    _ = ByteCountFormatStyle()
    _ = ByteCountFormatStyle.Units.all
    _ = UnitInformationStorage.bytes
    _ = UnitInformationStorage.kibibytes
    _ = MeasurementFormatter()
    _ = NumberFormatter()
    _ = DateFormatter()
    _ = DateComponentsFormatter()

    // ---- calendar / timezone ----
    _ = Calendar(identifier: .gregorian)
    _ = NSCalendar.current

    // ---- files / process / threading ----
    _ = FileManager.default
    _ = FileManager.SearchPathDirectory.documentDirectory
    _ = ProcessInfo.processInfo
    _ = ProcessInfo.processInfo.processIdentifier
    _ = ProcessInfo.processInfo.environment
    _ = OperationQueue.main
    _ = OperationQueue.defaultMaxConcurrentOperationCount
    _ = Thread.current
    _ = UserDefaults.standard
    _ = UserDefaults.standard.integer(forKey: "k")

    // ---- URLSession / HTTP ----
    _ = URLSession.shared
    _ = URLSessionConfiguration.default
    _ = URLSessionConfiguration.ephemeral
    _ = URLRequest.CachePolicy.useProtocolCachePolicy
    _ = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: nil)
    _ = URLCache.shared
    _ = URLCredentialStorage.shared
    _ = URLSessionTaskTransactionMetrics()

    // ---- notifications / run loop / timer ----
    _ = NotificationCenter.default
    _ = Notification.Name("dw.test")
    _ = RunLoop.main
    _ = Timer(timeInterval: 1, repeats: false) { _ in }
    _ = RunLoop.Mode.common

    // ---- predicates / expressions / serialization ----
    _ = NSPredicate(value: true)
    _ = NSExpression(forConstantValue: 1)
    _ = JSONSerialization()
    _ = PropertyListSerialization()
    _ = JSONEncoder()
    _ = JSONDecoder()

    // ---- attributed strings ----
    let att = AttributedString("hello")
    _ = att.characters
    _ = NSAttributedString(string: "x")

    // ---- bridges ----
    _ = UUID()
    _ = UUID().uuidString
    _ = IndexSet(integersIn: 0..<3)
    _ = IndexPath(index: 1)
    _ = CharacterSet.decimalDigits
    _ = CharacterSet.whitespaces
    _ = NSRegularExpression()
    _ = NSValue()
    _ = NSNumber(value: 42)
    _ = NSDecimalNumber()
    _ = Bundle.main
    _ = Bundle.main.bundlePath
}
