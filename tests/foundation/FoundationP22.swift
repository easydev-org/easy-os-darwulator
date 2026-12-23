// =====================================================================
// P22 — Foundation completeness: NSTimeZone, NSCoder/NSKeyedArchiver
// delegate, NSISO8601DateFormatter, NSFormatter, NSMeasurement/NSUnit,
// NSProgress, Process/NSPipe, NSXMLParser, NSURLSession configuration/
// cache/credentials, NSHost, NSItemProvider, NSUserActivity, NSPort/
// NSMachPort, NSFileWrapper, real HTTP NSURLSession path.
// =====================================================================

// ---- NSTimeZone -----------------------------------------------------------

@objc(NSTimeZone)
public class NSTimeZone: NSObject {
    private static let _system: NSTimeZone? = NSTimeZone(name: "UTC")
    private static let _default: NSTimeZone? = NSTimeZone(name: "UTC")
    public var name: String
    public var offset: Int

    public init(name: String) {
        self.name = name
        let tz = TimeZone(identifier: name)
        self.offset = tz?.secondsFromGMT ?? 0
        super.init()
    }
    @objc public override init() { self.name = "UTC"; self.offset = 0; super.init() }
    @objc(timeZoneWithName:) public class func timeZoneWithName(_ name: NSString) -> NSTimeZone? {
        let s = String(cString: name.utf8String()!)
        guard TimeZone(identifier: s) != nil else { return nil }
        return NSTimeZone(name: s)
    }
    public class func timeZone(name: String) -> NSTimeZone? {
        guard TimeZone(identifier: name) != nil else { return nil }
        return NSTimeZone(name: name)
    }
    @objc public class func systemTimeZone() -> NSTimeZone { return _system! }
    @objc public class func defaultTimeZone() -> NSTimeZone { return _default! }
    @objc public class func setDefaultTimeZone(_ tz: NSTimeZone) { _ = tz }
    @objc public class func localTimeZone() -> NSTimeZone { return _system! }
    @objc public class func knownTimeZoneNames() -> NSArray {
        let a = NSArray()
        for n in ["UTC", "GMT", "America/New_York", "America/Los_Angeles", "Europe/London", "Europe/Berlin", "Asia/Shanghai", "Asia/Tokyo", "Asia/Kolkata"] {
            a.addString(NSString(utf8String: n))
        }
        return a
    }
    @objc public class func timeZoneWithAbbreviation(_ abbr: NSString) -> NSTimeZone? {
        let s = String(cString: abbr.utf8String()!)
        switch s {
        case "UTC", "GMT", "Z": return NSTimeZone(name: "UTC")
        case "EST": return NSTimeZone(name: "America/New_York")
        case "PST": return NSTimeZone(name: "America/Los_Angeles")
        case "CET": return NSTimeZone(name: "Europe/Berlin")
        case "JST": return NSTimeZone(name: "Asia/Tokyo")
        case "CST": return NSTimeZone(name: "Asia/Shanghai")
        default: return nil
        }
    }
    @objc public func nameValue() -> NSString { return NSString(utf8String: name) }
    @objc public func secondsFromGMT() -> Int { return offset }
    @objc(secondsFromGMTForDate:) public func secondsFromGMT(for date: NSDate) -> Int { return offset }
    @objc public func abbreviation() -> NSString {
        if name == "UTC" || name == "GMT" { return NSString(utf8String: "GMT") }
        return NSString(utf8String: name)
    }
    @objc(abbreviationForDate:) public func abbreviation(for date: NSDate) -> NSString { return abbreviation() }
    @objc(isDaylightSavingTime) public func isDaylightSavingTime() -> Int32 { return 0 }
    @objc public func isEqualToTimeZone(_ other: NSTimeZone) -> Int32 { return other.name == name ? 1 : 0 }
    @objc public func nextDaylightSavingTimeTransition() -> NSDate? { return nil }
}

// ---- NSFormatter ----------------------------------------------------------

@objc(NSFormatter)
open class NSFormatter: NSObject {
    open func string(for obj: Any?) -> String? { return nil }
    open func attributedString(for obj: Any?, withDefaultAttributes attrs: [String: Any]? = nil) -> NSAttributedString? { return nil }
    open func getObjectValue(_ obj: AutoreleasingUnsafeMutablePointer<AnyObject?>?, for string: String, errorDescription error: AutoreleasingUnsafeMutablePointer<NSString?>?) -> Bool {
        obj?.pointee = NSString(utf8String: string)
        return true
    }
    open func isPartialStringValid(_ partialString: String, newEditingString: AutoreleasingUnsafeMutablePointer<NSString?>?, errorDescription error: AutoreleasingUnsafeMutablePointer<NSString?>?) -> Bool {
        return true
    }
    @objc(isPartialStringValid:newEditingString:errorDescription:) public func isPartialStringValidObjC(_ s: NSString, _ nes: UnsafeMutablePointer<UnsafeRawPointer?>?, _ err: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 { return 1 }
}

// ---- NSISO8601DateFormatter ----------------------------------------------

@objc(NSISO8601DateFormatter)
public class NSISO8601DateFormatter: NSFormatter {
    public struct Options: OptionSet {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public static let withYear = Options(rawValue: 1 << 0)
        public static let withMonth = Options(rawValue: 1 << 1)
        public static let withDay = Options(rawValue: 1 << 2)
        public static let withTime = Options(rawValue: 1 << 3)
        public static let withTimeZone = Options(rawValue: 1 << 4)
        public static let withFractionalSeconds = Options(rawValue: 1 << 5)
        public static let withSpaceBetweenDateAndTime = Options(rawValue: 1 << 6)
    }
    public var formatOptions: Options = [.withInternetDateTime]
    public var timeZone: TimeZone = TimeZone(secondsFromGMT: 0)

    public override init() { super.init() }

    public func string(from date: Date) -> String {
        let secs = Int64(date.timeIntervalSince1970.rounded(.down))
        let frac = date.timeIntervalSince1970 - Double(secs)
        let (y, mo, d, h, mi, s) = _dwCivilFromEpoch(secs + Int64(timeZone.secondsFromGMT))
        var out = String(format: "%04d-%02d-%02d", y, mo, d)
        if formatOptions.contains(.withTime) || formatOptions.contains(.withInternetDateTime) {
            out += (formatOptions.contains(.withSpaceBetweenDateAndTime) ? " " : "T")
            out += String(format: "%02d:%02d:%02d", h, mi, s)
            if formatOptions.contains(.withFractionalSeconds) {
                let ms = Int((frac * 1000).rounded())
                out += String(format: ".%03d", ms)
            }
        }
        if formatOptions.contains(.withTimeZone) || formatOptions.contains(.withInternetDateTime) {
            if timeZone.secondsFromGMT == 0 { out += "Z" }
            else {
                let off = timeZone.secondsFromGMT
                let sign = off >= 0 ? "+" : "-"
                let a = abs(off)
                out += String(format: "%@%02d:%02d", sign, a / 3600, (a % 3600) / 60)
            }
        }
        return out
    }
    public func date(from string: String) -> Date? {
        let chars = Array(string)
        var i = 0
        func readInt(_ n: Int) -> Int? {
            var v = 0
            var k = 0
            while k < n {
                if i >= chars.count || !chars[i].isNumber { return nil }
                v = v * 10 + Int(chars[i].asciiValue! - 48)
                i += 1; k += 1
            }
            return v
        }
        guard let y = readInt(4) else { return nil }
        guard i < chars.count && (chars[i] == "-" || chars[i] == "/") else { return nil }
        i += 1
        guard let mo = readInt(2) else { return nil }
        guard i < chars.count && (chars[i] == "-" || chars[i] == "/") else { return nil }
        i += 1
        guard let d = readInt(2) else { return nil }
        var h = 0, mi = 0, s = 0
        var frac = 0.0
        var tzOff = 0
        if i < chars.count && (chars[i] == "T" || chars[i] == "t" || chars[i] == " ") {
            i += 1
            guard let hh = readInt(2) else { return nil }
            guard i < chars.count && chars[i] == ":" else { return nil }
            i += 1
            guard let mm = readInt(2) else { return nil }
            h = hh; mi = mm
            if i < chars.count && chars[i] == ":" {
                i += 1
                guard let ss = readInt(2) else { return nil }
                s = ss
            }
            if i < chars.count && chars[i] == "." {
                i += 1
                var scale = 0.1
                while i < chars.count && chars[i].isNumber {
                    frac += Double(chars[i].asciiValue! - 48) * scale
                    scale /= 10; i += 1
                }
            }
            if i < chars.count && (chars[i] == "Z" || chars[i] == "z") {
                tzOff = 0; i += 1
            } else if i < chars.count && (chars[i] == "+" || chars[i] == "-") {
                let sign = chars[i] == "+" ? 1 : -1
                i += 1
                let oh = readInt(2) ?? 0
                if i < chars.count && chars[i] == ":" { i += 1 }
                let om = readInt(2) ?? 0
                tzOff = sign * (oh * 3600 + om * 60)
            }
        }
        let epoch = Int64(dw_epoch_from_civil(Int32(y), Int32(mo), Int32(d), Int32(h), Int32(mi), Int32(s)))
        return Date(timeIntervalSince1970: Double(epoch - Int64(tzOff)) + frac)
    }
    @objc public func stringFromDate(_ date: NSDate) -> NSString {
        return NSString(utf8String: string(from: Date(timeIntervalSince1970: date.timeIntervalSince1970())))
    }
    @objc public func dateFromString(_ s: NSString) -> NSDate? {
        guard let p = s.utf8String(), let d = date(from: String(cString: p)) else { return nil }
        return NSDate(timeIntervalSince1970: d.timeIntervalSince1970)
    }
    @objc public func setFormatOptions(_ o: UInt) { formatOptions = Options(rawValue: o) }
    @objc public func formatOptionsValue() -> UInt { return formatOptions.rawValue }
    @objc public func setTimeZoneObj(_ tz: NSTimeZone) { timeZone = TimeZone(secondsFromGMT: tz.offset) }
}

public extension NSISO8601DateFormatter.Options {
    static let withInternetDateTime: NSISO8601DateFormatter.Options = [.withYear, .withMonth, .withDay, .withTime, .withTimeZone]
}

/// Convert epoch seconds to UTC civil (y, mo, d, h, mi, s).
public func _dwCivilFromEpoch(_ epoch: Int64) -> (Int, Int, Int, Int, Int, Int) {
    let secs = Int(epoch)
    let days = secs >= 0 ? secs / 86400 : (secs - 86399) / 86400
    var rem = secs - days * 86400
    let h = rem / 3600; rem %= 3600
    let mi = rem / 60; let s = rem % 60
    // days_from_civil inverse (Howard Hinnant)
    let z = Int64(days) + 719468
    let era = (z >= 0 ? z : z - 146096) / 146097
    let doe = z - era * 146097
    let yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365
    var y = yoe + era * 400
    let doy = doe - (365 * yoe + yoe / 4 - yoe / 100)
    let mp = (5 * doy + 2) / 153
    let d = doy - (153 * mp + 2) / 5 + 1
    let m = mp < 10 ? mp + 3 : mp - 9
    if m <= 2 { y += 1 }
    return (Int(y), Int(m), Int(d), h, mi, s)
}

// ---- NSMeasurement / NSUnit ----------------------------------------------

public class NSUnit: NSObject {
    public let symbol: String
    public init(symbol: String) { self.symbol = symbol; super.init() }
    open func converterToBase() -> (Double) -> Double { return { $0 } }
    open func baseUnit() -> NSUnit { return self }
    open func isEqual(_ other: NSUnit) -> Bool { return other.symbol == symbol }
}
public class NSDimension: NSUnit {
    public override init(symbol: String) { super.init(symbol: symbol) }
    public override func baseUnit() -> NSUnit { return self }
}
public class NSUnitLength: NSDimension {
    public let factor: Double
    public init(symbol: String, factorToMeters: Double) { self.factor = factorToMeters; super.init(symbol: symbol) }
    public override func converterToBase() -> (Double) -> Double { return { $0 * self.factor } }
    public static let meters = NSUnitLength(symbol: "m", factorToMeters: 1.0)
    public static let kilometers = NSUnitLength(symbol: "km", factorToMeters: 1000.0)
    public static let centimeters = NSUnitLength(symbol: "cm", factorToMeters: 0.01)
    public static let millimeters = NSUnitLength(symbol: "mm", factorToMeters: 0.001)
    public static let miles = NSUnitLength(symbol: "mi", factorToMeters: 1609.344)
    public static let feet = NSUnitLength(symbol: "ft", factorToMeters: 0.3048)
    public static let inches = NSUnitLength(symbol: "in", factorToMeters: 0.0254)
    public static let yards = NSUnitLength(symbol: "yd", factorToMeters: 0.9144)
}
public class NSUnitMass: NSDimension {
    public let factor: Double
    public init(symbol: String, factorToKG: Double) { self.factor = factorToKG; super.init(symbol: symbol) }
    public override func converterToBase() -> (Double) -> Double { return { $0 * self.factor } }
    public static let kilograms = NSUnitMass(symbol: "kg", factorToKG: 1.0)
    public static let grams = NSUnitMass(symbol: "g", factorToKG: 0.001)
    public static let milligrams = NSUnitMass(symbol: "mg", factorToKG: 0.000001)
    public static let pounds = NSUnitMass(symbol: "lb", factorToKG: 0.45359237)
    public static let ounces = NSUnitMass(symbol: "oz", factorToKG: 0.028349523125)
}
public class NSUnitDuration: NSDimension {
    public let factor: Double
    public init(symbol: String, factorToSeconds: Double) { self.factor = factorToSeconds; super.init(symbol: symbol) }
    public override func converterToBase() -> (Double) -> Double { return { $0 * self.factor } }
    public static let seconds = NSUnitDuration(symbol: "s", factorToSeconds: 1.0)
    public static let minutes = NSUnitDuration(symbol: "min", factorToSeconds: 60.0)
    public static let hours = NSUnitDuration(symbol: "h", factorToSeconds: 3600.0)
    public static let milliseconds = NSUnitDuration(symbol: "ms", factorToSeconds: 0.001)
}
public class NSUnitTemperature: NSDimension {
    public let kind: Int // 0 kelvin, 1 celsius, 2 fahrenheit
    public init(symbol: String, kind: Int) { self.kind = kind; super.init(symbol: symbol) }
    public override func converterToBase() -> (Double) -> Double {
        switch kind {
        case 1: return { $0 + 273.15 }
        case 2: return { ($0 - 32.0) * 5.0 / 9.0 + 273.15 }
        default: return { $0 }
        }
    }
    public static let kelvin = NSUnitTemperature(symbol: "K", kind: 0)
    public static let celsius = NSUnitTemperature(symbol: "°C", kind: 1)
    public static let fahrenheit = NSUnitTemperature(symbol: "°F", kind: 2)
}
public class NSUnitTime: NSUnitDuration {}
public class NSUnitArea: NSDimension {
    public let factor: Double
    public init(symbol: String, factorToSqMeters: Double) { self.factor = factorToSqMeters; super.init(symbol: symbol) }
    public override func converterToBase() -> (Double) -> Double { return { $0 * self.factor } }
    public static let squareMeters = NSUnitArea(symbol: "m²", factorToSqMeters: 1.0)
    public static let squareKilometers = NSUnitArea(symbol: "km²", factorToSqMeters: 1_000_000.0)
    public static let hectares = NSUnitArea(symbol: "ha", factorToSqMeters: 10_000.0)
    public static let acres = NSUnitArea(symbol: "ac", factorToSqMeters: 4046.8564224)
}
public class NSUnitVolume: NSDimension {
    public let factor: Double
    public init(symbol: String, factorToLiters: Double) { self.factor = factorToLiters; super.init(symbol: symbol) }
    public override func converterToBase() -> (Double) -> Double { return { $0 * self.factor } }
    public static let liters = NSUnitVolume(symbol: "L", factorToLiters: 1.0)
    public static let milliliters = NSUnitVolume(symbol: "mL", factorToLiters: 0.001)
    public static let gallons = NSUnitVolume(symbol: "gal", factorToLiters: 3.785411784)
}

@objc(NSMeasurement)
public class NSMeasurement: NSObject {
    public let doubleValue: Double
    public let unit: NSUnit
    public init(doubleValue: Double, unit: NSUnit) {
        self.doubleValue = doubleValue; self.unit = unit
        super.init()
    }
    @objc public func value() -> Double { return doubleValue }
    @objc public func unitValue() -> NSUnit { return unit }
    public func converting(to other: NSUnit) -> NSMeasurement {
        let base = unit.converterToBase()(doubleValue)
        if other is NSUnitTemperature {
            let k = base
            let t = other as! NSUnitTemperature
            switch t.kind {
            case 1: return NSMeasurement(doubleValue: k - 273.15, unit: other)
            case 2: return NSMeasurement(doubleValue: (k - 273.15) * 9.0 / 5.0 + 32.0, unit: other)
            default: return NSMeasurement(doubleValue: k, unit: other)
            }
        }
        // Invert the target's linear converter: x * factor = base
        let f = _linearFactor(other)
        return NSMeasurement(doubleValue: f != 0 ? base / f : base, unit: other)
    }
    private func _linearFactor(_ u: NSUnit) -> Double {
        if let l = u as? NSUnitLength { return l.factor }
        if let m = u as? NSUnitMass { return m.factor }
        if let d = u as? NSUnitDuration { return d.factor }
        if let a = u as? NSUnitArea { return a.factor }
        if let v = u as? NSUnitVolume { return v.factor }
        return 1.0
    }
    public func adding(_ m: NSMeasurement) -> NSMeasurement {
        return NSMeasurement(doubleValue: doubleValue + m.converting(to: unit).doubleValue, unit: unit)
    }
    public func subtracting(_ m: NSMeasurement) -> NSMeasurement {
        return NSMeasurement(doubleValue: doubleValue - m.converting(to: unit).doubleValue, unit: unit)
    }
    public func isEqual(to other: NSMeasurement) -> Bool {
        return abs(other.converting(to: unit).doubleValue - doubleValue) < 1e-9
    }
    @objc public func measurementByConvertingToUnit(_ u: NSUnit) -> NSMeasurement { return converting(to: u) }
    @objc public func measurementByAddingMeasurement(_ m: NSMeasurement) -> NSMeasurement { return adding(m) }
    @objc public func measurementBySubtractingMeasurement(_ m: NSMeasurement) -> NSMeasurement { return subtracting(m) }
    @objc public func isEqual(_ other: NSMeasurement) -> Int32 { return isEqual(to: other) ? 1 : 0 }
    public var description: String { return "\(doubleValue) \(unit.symbol)" }
}

// ---- NSProgress -----------------------------------------------------------

@objc(NSProgress)
public class NSProgress: NSObject {
    public var totalUnitCount: Int64 = 0
    public var completedUnitCount: Int64 = 0
    public var kind: String = "NSProgressKindFile"
    public var userInfo: [String: Any] = [:]
    public var cancelled: Bool = false
    public var paused: Bool = false
    public var cancellable: Bool = true
    public var pausable: Bool = false
    public var fractionCompleted: Double {
        if totalUnitCount <= 0 { return 0 }
        return Double(completedUnitCount) / Double(totalUnitCount)
    }
    public var isIndeterminate: Bool { return totalUnitCount <= 0 }
    public var isFinished: Bool { return totalUnitCount > 0 && completedUnitCount >= totalUnitCount }
    public var localizedDescription: String = ""
    public var localizedAdditionalDescription: String = ""
    public var completed: (() -> Void)? = nil
    public var cancellationHandler: (() -> Void)? = nil
    private var children: [NSProgress] = []
    private weak var parent: NSProgress? = nil
    public override init() { super.init() }
    public class func discreteProgress(totalUnitCount total: Int64) -> NSProgress {
        let p = NSProgress(); p.totalUnitCount = total; return p
    }
    @objc public class func progressWithTotalUnitCount(_ total: Int64) -> NSProgress { return discreteProgress(totalUnitCount: total) }
    @objc public func setTotalUnitCount(_ v: Int64) { totalUnitCount = v }
    @objc public func totalUnitCountValue() -> Int64 { return totalUnitCount }
    @objc public func setCompletedUnitCount(_ v: Int64) { completedUnitCount = v }
    @objc public func completedUnitCountValue() -> Int64 { return completedUnitCount }
    @objc public func setLocalizedDescription(_ s: NSString?) { localizedDescription = s.map { String(cString: $0.utf8String()!) } ?? "" }
    @objc public func localizedDescriptionValue() -> NSString { return NSString(utf8String: localizedDescription) }
    @objc public func setUserInfoObject(_ obj: AnyObject?, forKey key: NSString) {
        if let k = key.utf8String() { userInfo[String(cString: k)] = obj }
    }
    @objc public func cancel() {
        cancelled = true
        cancellationHandler?()
    }
    @objc public func pause() { paused = true }
    @objc public func resume() { paused = false }
    @objc public func setPausable(_ v: Int32) { pausable = v != 0 }
    @objc public func setCancellable(_ v: Int32) { cancellable = v != 0 }
    @objc public func isCancelled() -> Int32 { return cancelled ? 1 : 0 }
    @objc public func isPaused() -> Int32 { return paused ? 1 : 0 }
    @objc public func isFinishedValue() -> Int32 { return isFinished ? 1 : 0 }
    @objc public func fractionCompletedValue() -> Double { return fractionCompleted }
    @objc public func setCompletionHandler(_ b: @escaping @convention(block) () -> Void) { completed = { b() } }
    @objc public func setCancellationHandler(_ b: @escaping @convention(block) () -> Void) { cancellationHandler = { b() } }
    @objc public func addChild(_ p: NSProgress, withPendingUnitCount pending: Int64) {
        p.parent = self
        children.append(p)
        totalUnitCount += p.totalUnitCount
    }
    @objc public func becomeCurrent() {}
    @objc public func resignCurrent() {}
    @objc public class func currentProgress() -> NSProgress? { return nil }
    @objc public func publish() {}
    @objc public func unpublish() {}
    @objc public func addChildProgress(_ p: NSProgress, withPendingUnitCount pending: Int64) { addChild(p, withPendingUnitCount: pending) }
}

// ---- Process (NSTask) + NSPipe --------------------------------------------

@objc(NSPipe)
public class NSPipe: NSObject {
    public var readHandle: NSFileHandle
    public var writeHandle: NSFileHandle
    public override init() {
        readHandle = NSFileHandle(contentsOfFile: "")
        writeHandle = NSFileHandle(contentsOfFile: "")
        super.init()
    }
    @objc public func fileHandleForReading() -> NSFileHandle { return readHandle }
    @objc public func fileHandleForWriting() -> NSFileHandle { return writeHandle }
    @objc public class func pipe() -> NSPipe { return NSPipe() }
}

@_silgen_name("dw_proc_run")
func _dwProcRun(_ path: UnsafePointer<CChar>?, _ argv: UnsafePointer<UInt8>?, _ argvLen: Int, _ stdinData: UnsafePointer<UInt8>?, _ stdinLen: Int, _ outBuf: UnsafeMutablePointer<UnsafeMutablePointer<UInt8>?>, _ outLen: UnsafeMutablePointer<Int>, _ errBuf: UnsafeMutablePointer<UnsafeMutablePointer<UInt8>?>, _ errLen: UnsafeMutablePointer<Int>) -> Int32
@_silgen_name("dw_net_free")
func _dwNetFree(_ p: UnsafeMutablePointer<UInt8>?)

@objc(NSTask)
public class NSTask: NSObject {
    public var launchPath: String? = nil
    public var arguments: [String] = []
    public var environment: [String: String]? = nil
    public var currentDirectoryPath: String? = nil
    public var standardInput: Any? = nil
    public var standardOutput: Any? = nil
    public var standardError: Any? = nil
    public var terminationStatusValue: Int32 = 0
    public var isRunningValue: Bool = false
    public var processIdentifierValue: Int32 = 0
    public var launched: Bool = false
    public var outputData: Data = Data()
    public var errorData: Data = Data()
    public var terminationHandler: (() -> Void)? = nil
    private var terminationReasonValue: Int = 1

    public override init() { super.init() }
    @objc public func setLaunchPath(_ p: NSString?) { launchPath = p.map { String(cString: $0.utf8String()!) } }
    @objc public func launchPathValue() -> NSString? { return launchPath.map { NSString(utf8String: $0) } }
    @objc public func setArguments(_ a: NSArray) {
        var out: [String] = []
        for i in 0..<a.count() { if let s = a.stringAt(i) { out.append(String(cString: s.utf8String()!)) } }
        arguments = out
    }
    @objc public func argumentsValue() -> NSArray {
        let a = NSArray()
        for s in arguments { a.addString(NSString(utf8String: s)) }
        return a
    }
    @objc public func setEnvironment(_ e: NSDictionary?) {
        guard let e else { environment = nil; return }
        var out: [String: String] = [:]
        let keys = e.allKeys()
        for i in 0..<keys.count() {
            if let k = keys.stringAt(i)?.utf8String(), let v = e.stringForKey(NSString(utf8String: k))?.utf8String() {
                out[String(cString: k)] = String(cString: v)
            }
        }
        environment = out
    }
    @objc public func setCurrentDirectoryPath(_ p: NSString?) { currentDirectoryPath = p.map { String(cString: $0.utf8String()!) } }
    @objc public func setStandardInput(_ o: AnyObject?) { standardInput = o }
    @objc public func setStandardOutput(_ o: AnyObject?) { standardOutput = o }
    @objc public func setStandardError(_ o: AnyObject?) { standardError = o }

    private func runProcess() {
        guard let lp = launchPath else { terminationStatusValue = -1; return }
        var argv: [UInt8] = []
        argv.append(contentsOf: Array(lp.utf8)); argv.append(0)
        for a in arguments { argv.append(contentsOf: Array(a.utf8)); argv.append(0) }
        var outP: UnsafeMutablePointer<UInt8>? = nil
        var outL = 0
        var errP: UnsafeMutablePointer<UInt8>? = nil
        var errL = 0
        let stdinBytes: [UInt8] = []
        let rc = lp.withCString { cpath in
            _dwProcRun(cpath, argv, argv.count, stdinBytes.isEmpty ? nil : stdinBytes, 0, &outP, &outL, &errP, &errL)
        }
        terminationStatusValue = rc
        if let p = outP, outL > 0 {
            outputData = Data(NSData(bytes: p, count: outL))
            _dwNetFree(p)
        } else { outputData = Data() }
        if let p = errP, errL > 0 {
            errorData = Data(NSData(bytes: p, count: errL))
            _dwNetFree(p)
        } else { errorData = Data() }
        launched = true
        isRunningValue = false
        if let h = terminationHandler { h() }
    }
    @objc public func launch() {
        runProcess()
    }
    public func launchAndReturnError(_ error: AutoreleasingUnsafeMutablePointer<NSString?>?) -> Bool {
        runProcess()
        return launched && terminationStatusValue >= 0
    }
    @objc public func launchAndReturnErrorObjC(_ err: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
        return launchAndReturnError(nil) ? 1 : 0
    }
    @objc public func waitUntilExit() { if !launched { runProcess() } }
    @objc public func terminate() { isRunningValue = false }
    @objc public func interrupt() { isRunningValue = false }
    @objc public func isRunning() -> Int32 { return isRunningValue ? 1 : 0 }
    @objc public func terminationStatus() -> Int32 { return terminationStatusValue }
    @objc public func terminationReason() -> Int { return terminationReasonValue }
    @objc public func processIdentifier() -> Int32 { return processIdentifierValue }
    @objc public func setTerminationHandler(_ b: @escaping @convention(block) () -> Void) { terminationHandler = { b() } }
    @objc public class func launchedProcess() -> NSTask { return NSTask() }
    @objc public func standardOutputData() -> NSData { return outputData.ns }
    @objc public func standardErrorData() -> NSData { return errorData.ns }
}
public typealias Process = NSTask

// ---- NSXMLParser (minimal well-formedness + element events) ---------------

@objc(NSXMLParser)
public class NSXMLParser: NSObject {
    public struct ParseError: Error { public let code: Int; public let message: String }
    private let source: String
    private var delegate: NSXMLParserDelegate? = nil
    public var shouldProcessNamespaces: Bool = false
    public var shouldReportNamespacePrefixes: Bool = false
    public var shouldResolveExternalEntities: Bool = false
    public var parseError: Error? = nil
    public var events: [String] = []
    public var parseCount: Int = 0

    public init(data: Data) {
        self.source = String(decoding: data.bytes, as: UTF8.self)
        super.init()
    }
    public convenience init(contentsOf url: URL) {
        let d = NSData(contentsOfFile: url.path)
        self.init(data: d.map { Data($0) } ?? Data())
    }
    public convenience init(stream: Any) { self.init(data: Data()) }
    @objc(initWithData:) public convenience init(nsdata: NSData) { self.init(data: Data(nsdata)) }
    public func setDelegate(_ d: NSXMLParserDelegate?) { delegate = d }

    public func parse() -> Bool {
        parseCount += 1
        events = []
        let chars = Array(source)
        var i = 0
        var stack: [String] = []
        var sawRoot = false
        var ok = true
        func skipTo(_ s: String) -> Bool {
            let pat = Array(s)
            while i + pat.count <= chars.count {
                var match = true
                var k = 0
                while k < pat.count {
                    if chars[i + k] != pat[k] { match = false; break }
                    k += 1
                }
                if match { return true }
                i += 1
            }
            return false
        }
        while i < chars.count {
            if chars[i] != "<" {
                var text = ""
                while i < chars.count && chars[i] != "<" { text.append(chars[i]); i += 1 }
                let t = _xmlDecode(text)
                if !t.isEmpty {
                    events.append("text:\(t)")
                    delegate?.parser(self, foundCharacters: t)
                }
                continue
            }
            i += 1
            if i >= chars.count { ok = false; break }
            if chars[i] == "?" { // processing instruction
                if !skipTo("?>") { ok = false; break }
                i += 2
            } else if chars[i] == "!" {
                if i + 2 < chars.count && chars[i + 1] == "-" && chars[i + 2] == "-" {
                    i += 3
                    if !skipTo("-->") { ok = false; break }
                    i += 3
                } else if i + 1 < chars.count && chars[i + 1] == "[" { // CDATA
                    if !skipTo("[CDATA[") { ok = false; break }
                    i += 7
                    var text = ""
                    while i < chars.count && !(chars[i] == "]" && i + 2 < chars.count && chars[i + 1] == "]" && chars[i + 2] == ">") {
                        text.append(chars[i]); i += 1
                    }
                    i += 3
                    events.append("text:\(text)")
                    delegate?.parser(self, foundCDATA: text)
                } else { // DOCTYPE
                    if !skipTo(">") { ok = false; break }
                    i += 1
                }
            } else if chars[i] == "/" { // closing tag
                i += 1
                var name = ""
                while i < chars.count && chars[i] != ">" && !chars[i].isWhitespace { name.append(chars[i]); i += 1 }
                while i < chars.count && chars[i] != ">" { i += 1 }
                i += 1
                if stack.last != name { ok = false; break }
                stack.removeLast()
                events.append("end:\(name)")
                delegate?.parser(self, didEndElement: name, namespaceURI: nil, qualifiedName: nil)
            } else {
                var name = ""
                while i < chars.count && !chars[i].isWhitespace && chars[i] != ">" && chars[i] != "/" { name.append(chars[i]); i += 1 }
                if name.isEmpty { ok = false; break }
                var attrs: [String: String] = [:]
                var selfClosing = false
                while i < chars.count {
                    while i < chars.count && chars[i].isWhitespace { i += 1 }
                    if i >= chars.count { break }
                    if chars[i] == "/" { selfClosing = true; i += 1; continue }
                    if chars[i] == ">" { i += 1; break }
                    var an = ""
                    while i < chars.count && chars[i] != "=" && !chars[i].isWhitespace && chars[i] != ">" { an.append(chars[i]); i += 1 }
                    while i < chars.count && chars[i].isWhitespace { i += 1 }
                    if i < chars.count && chars[i] == "=" {
                        i += 1
                        while i < chars.count && chars[i].isWhitespace { i += 1 }
                        if i < chars.count && (chars[i] == "\"" || chars[i] == "'") {
                            let q = chars[i]; i += 1
                            var av = ""
                            while i < chars.count && chars[i] != q { av.append(chars[i]); i += 1 }
                            if i < chars.count { i += 1 }
                            attrs[an] = _xmlDecode(av)
                        }
                    }
                }
                if stack.isEmpty {
                    if sawRoot { ok = false; break }
                    sawRoot = true
                }
                events.append("start:\(name)")
                delegate?.parser(self, didStartElement: name, namespaceURI: nil, qualifiedName: nil, attributes: attrs)
                if !selfClosing { stack.append(name) }
                else {
                    events.append("end:\(name)")
                    delegate?.parser(self, didEndElement: name, namespaceURI: nil, qualifiedName: nil)
                }
            }
        }
        if !stack.isEmpty { ok = false }
        if !sawRoot { ok = false }
        if ok {
            delegate?.parserDidEndDocument(self)
        } else {
            let e = ParseError(code: 1, message: "XML parse error")
            parseError = e
            delegate?.parser(self, parseErrorOccurred: e)
        }
        return ok
    }
}

private func _xmlDecode(_ s: String) -> String {
    var out = ""
    let chars = Array(s)
    var i = 0
    while i < chars.count {
        if chars[i] == "&" {
            var j = i + 1
            var ent = ""
            while j < chars.count && chars[j] != ";" && ent.count < 10 { ent.append(chars[j]); j += 1 }
            if j < chars.count && chars[j] == ";" {
                switch ent {
                case "amp": out.append("&"); i = j + 1; continue
                case "lt": out.append("<"); i = j + 1; continue
                case "gt": out.append(">"); i = j + 1; continue
                case "quot": out.append("\""); i = j + 1; continue
                case "apos": out.append("'"); i = j + 1; continue
                default:
                    if ent.hasPrefix("#x") || ent.hasPrefix("#X") {
                        if let v = UInt32(ent.dropFirst(2), radix: 16), let sc = UnicodeScalar(v) {
                            out.unicodeScalars.append(sc); i = j + 1; continue
                        }
                    } else if ent.hasPrefix("#") {
                        if let v = UInt32(ent.dropFirst()), let sc = UnicodeScalar(v) {
                            out.unicodeScalars.append(sc); i = j + 1; continue
                        }
                    }
                }
            }
        }
        out.append(chars[i]); i += 1
    }
    return out
}

public protocol NSXMLParserDelegate: AnyObject {
    func parser(_ parser: NSXMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String: String])
    func parser(_ parser: NSXMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?)
    func parser(_ parser: NSXMLParser, foundCharacters string: String)
    func parser(_ parser: NSXMLParser, foundCDATA CDATABlock: String)
    func parser(_ parser: NSXMLParser, parseErrorOccurred parseError: Error)
    func parserDidStartDocument(_ parser: NSXMLParser)
    func parserDidEndDocument(_ parser: NSXMLParser)
}
public extension NSXMLParserDelegate {
    func parser(_ parser: NSXMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String: String]) {}
    func parser(_ parser: NSXMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?) {}
    func parser(_ parser: NSXMLParser, foundCharacters string: String) {}
    func parser(_ parser: NSXMLParser, foundCDATA CDATABlock: String) {}
    func parser(_ parser: NSXMLParser, parseErrorOccurred parseError: Error) {}
    func parserDidStartDocument(_ parser: NSXMLParser) {}
    func parserDidEndDocument(_ parser: NSXMLParser) {}
}

// ---- NSHost ---------------------------------------------------------------

@objc(NSHost)
public class NSHost: NSObject {
    public let nameValue: String
    public let addressesValue: [String]
    public init(name: String, addresses: [String]) {
        self.nameValue = name; self.addressesValue = addresses; super.init()
    }
    @objc public class func currentHost() -> NSHost { return NSHost(name: "localhost", addresses: ["127.0.0.1"]) }
    @objc public class func hostWithName(_ name: NSString?) -> NSHost? {
        guard let name else { return nil }
        let s = String(cString: name.utf8String()!)
        if s == "localhost" { return NSHost(name: "localhost", addresses: ["127.0.0.1"]) }
        // numeric IPv4 only
        let parts = s.split(separator: ".")
        if parts.count == 4 && parts.allSatisfy({ Int($0) != nil }) {
            return NSHost(name: s, addresses: [s])
        }
        return nil
    }
    @objc public func name() -> NSString { return NSString(utf8String: nameValue) }
    @objc public func addresses() -> NSArray {
        let a = NSArray()
        for s in addressesValue { a.addString(NSString(utf8String: s)) }
        return a
    }
    @objc public func address() -> NSString? { return NSString(utf8String: addressesValue.first ?? "") }
    @objc public func isEqualToHost(_ other: NSHost) -> Int32 { return other.nameValue == nameValue ? 1 : 0 }
}

// ---- NSItemProvider / NSUserActivity / NSPort / NSMachPort ---------------

@objc(NSItemProvider)
open class NSItemProvider: NSObject {
    public var registeredTypes: [String] = []
    private var dataByType: [String: Data] = [:]
    private var stringByType: [String: String] = [:]
    private var objectByType: [String: AnyObject] = [:]
    private var loadHandlers: [String: (Any?, Error?) -> Void] = [:]
    public var suggestedName: String? = nil

    public override init() { super.init() }
    public init(object: AnyObject?, typeIdentifier: String) {
        super.init()
        registeredTypes.append(typeIdentifier)
        objectByType[typeIdentifier] = object
        if let s = object as? String { stringByType[typeIdentifier] = s }
        if let s = object as? NSString, let p = s.utf8String() { stringByType[typeIdentifier] = String(cString: p) }
        if let d = object as? Data { dataByType[typeIdentifier] = d }
        if let d = object as? NSData { dataByType[typeIdentifier] = Data(d) }
    }
    @objc(initWithObject:typeIdentifier:) public convenience init(item: AnyObject?, type: NSString) {
        self.init(object: item, typeIdentifier: type.utf8String().map { String(cString: $0) } ?? "public.item")
    }
    @objc public func registerDataRepresentationForTypeIdentifier(_ type: NSString, visibility: Int, loadHandler: @escaping @convention(block) () -> NSData?) {
        let t = String(cString: type.utf8String()!)
        if !registeredTypes.contains(t) { registeredTypes.append(t) }
        if let d = loadHandler() { dataByType[t] = Data(d) }
    }
    @objc public func registerObject(_ obj: AnyObject, visibility: Int, typeIdentifier: NSString) {
        let t = String(cString: typeIdentifier.utf8String()!)
        if !registeredTypes.contains(t) { registeredTypes.append(t) }
        objectByType[t] = obj
    }
    @objc public func registerDataRepresentation(_ type: NSString, data: NSData) {
        let t = String(cString: type.utf8String()!)
        if !registeredTypes.contains(t) { registeredTypes.append(t) }
        dataByType[t] = Data(data)
    }
    @objc public func hasItemConformingToTypeIdentifier(_ type: NSString) -> Int32 {
        let t = String(cString: type.utf8String()!)
        return registeredTypes.contains(t) ? 1 : 0
    }
    @objc public func loadDataRepresentation(forTypeIdentifier type: NSString, completionHandler: @escaping @convention(block) (NSData?, NSError?) -> Void) {
        let t = String(cString: type.utf8String()!)
        if let d = dataByType[t] { completionHandler(d.ns, nil) }
        else if let s = stringByType[t] { completionHandler(Data(Array(s.utf8)).ns, nil) }
        else {
            let ui = NSDictionary()
            ui.setString(NSString(utf8String: "NSLocalizedDescription"), NSString(utf8String: "no representation"))
            completionHandler(nil, NSError(domain: "NSItemProviderErrorDomain", code: -1000, userInfo: ui))
        }
    }
    @objc public func loadDataRepresentationObjC(_ type: NSString, completionHandler: @escaping @convention(block) (NSData?, NSObject?) -> Void) {
        loadDataRepresentation(forTypeIdentifier: type) { d, e in completionHandler(d, e) }
    }
    public func loadObject<T>(ofClass cls: T.Type, completionHandler: @escaping (T?, Error?) -> Void) {
        if let o = objectByType.values.first as? T { completionHandler(o, nil) }
        else if let s = stringByType.values.first as? T { completionHandler(s, nil) }
        else { completionHandler(nil, nil) }
    }
    @objc public func canLoadObject(ofClass cls: AnyClass) -> Int32 {
        return objectByType.isEmpty ? 0 : 1
    }
    public func loadDataRepresentation(forTypeIdentifier type: String) async throws -> Data {
        let t = type
        if let d = dataByType[t] { return d }
        if let s = stringByType[t] { return Data(Array(s.utf8)) }
        throw NSError(domain: "NSItemProviderErrorDomain", code: -1000, userInfo: nil)
    }
    public static func object(withItemProviderData data: Data, typeIdentifier: String) throws -> NSItemProvider {
        return NSItemProvider(object: data.ns, typeIdentifier: typeIdentifier)
    }
    public func loadTransferable<T>(type: T.Type) async throws -> T? { return nil }
}

@objc(NSUserActivity)
open class NSUserActivity: NSObject {
    public let activityType: String
    public var title: String? = nil
    public var userInfo: [String: Any] = [:]
    public var needsSave: Bool = false
    public var isActive: Bool = false
    public var webpageURL: URL? = nil
    public var targetContentIdentifier: String? = nil
    public var requiredUserInfoKeys: Set<String>? = nil
    public var keywords: [String] = []
    public var delegate: AnyObject? = nil
    private var _persistentIdentifier: String
    public init(activityType: String) {
        self.activityType = activityType
        self._persistentIdentifier = "activity-\(activityType)"
        super.init()
    }
    @objc(initWithActivityType:) public convenience init(type: NSString) {
        self.init(activityType: String(cString: type.utf8String()!))
    }
    open func becomeCurrent() { isActive = true }
    open func invalidate() { isActive = false }
    open func addUserInfoEntries(from other: [String: Any]) {
        for (k, v) in other { userInfo[k] = v }
        needsSave = true
    }
    @objc public func setUserInfoObject(_ obj: AnyObject?, forKey key: NSString) {
        if let k = key.utf8String() { userInfo[String(cString: k)] = obj; needsSave = true }
    }
    @objc public func userInfoValue() -> NSDictionary {
        let d = NSDictionary()
        for (k, v) in userInfo {
            if let o = v as? NSObject { d.setObject(o, forKey: NSString(utf8String: k)) }
        }
        return d
    }
    @objc public func setTitle(_ t: NSString?) { title = t.map { String(cString: $0.utf8String()!) } }
    @objc public func titleValue() -> NSString? { return title.map { NSString(utf8String: $0) } }
    @objc public func setNeedsSave(_ v: Int32) { needsSave = v != 0 }
    @objc public func persistentIdentifier() -> NSString { return NSString(utf8String: _persistentIdentifier) }
    public class func buildFromData(_ data: Data) -> NSUserActivity? { return nil }
}

@objc(NSPort)
open class NSPort: NSObject {
    public var portName: String
    public var messageCount: Int = 0
    public var pendingMessages: [Any] = []
    public var delegate: AnyObject? = nil
    public init(name: String) { self.portName = name; super.init() }
    @objc public override init() { self.portName = "port"; super.init() }
    open func invalidate() {}
    open func isValid() -> Bool { return true }
    open func sendBeforeDate(_ limitDate: NSDate, components: NSArray?, from reserve: NSPort?, reserved: Int) -> Bool { return true }
    open func removeFromRunLoop(_ runLoop: NSRunLoop, forMode mode: String) {}
    open func scheduleInRunLoop(_ runLoop: NSRunLoop, forMode mode: String) {}
    @objc public func portNameValue() -> NSString { return NSString(utf8String: portName) }
    public static let defaultLocalPort = "NSDefaultLocalPort"
}

@objc(NSMachPort)
open class NSMachPort: NSPort {
    public var machPort: UInt32 = 0
    public init(machPort: UInt32) {
        self.machPort = machPort
        super.init(name: "mach-\(machPort)")
    }
    public override init() { super.init(name: "mach-0") }
    @objc public class func portWithMachPort(_ p: UInt32) -> NSMachPort { return NSMachPort(machPort: p) }
    @objc public func machPortValue() -> UInt32 { return machPort }
    @objc public class func machPort() -> UInt32 { return 0x103 }
}

@objc(NSMessagePort)
open class NSMessagePort: NSPort {
    public override init() { super.init(name: "message") }
}

// ---- NSFileWrapper --------------------------------------------------------

@objc(NSFileWrapper)
open class NSFileWrapper: NSObject {
    public var preferredFilename: String?
    public var filename: String?
    public var isDirectory: Bool = false
    public var isRegularFile: Bool = false
    public var fileWrappers: [String: NSFileWrapper] = [:]
    public var regularFileContents: Data? = nil
    public var symbolicLinkDestination: String? = nil
    public var fileAttributes: [String: Any] = [:]
    private var _serialized: Data? = nil

    public override init() { super.init() }
    public init(directoryWithFileWrappers wrappers: [String: NSFileWrapper]) {
        super.init()
        self.isDirectory = true
        self.fileWrappers = wrappers
    }
    public init(regularFileWithContents contents: Data) {
        super.init()
        self.isRegularFile = true
        self.regularFileContents = contents
    }
    public init(symbolicLinkWithDestinationURL url: URL) {
        super.init()
        self.symbolicLinkDestination = url.path
    }
    public init?(url: URL, options: Int, error: AutoreleasingUnsafeMutablePointer<NSString?>?) {
        super.init()
        let fm = NSFileManager.defaultManager()
        var isDir: Int32 = 0
        if url.path.withCString({ dw_fs_exists($0) }) == 0 { return nil }
        let isD = url.path.withCString { p in _dwP22IsDir(p) }
        isDir = isD
        if isDir != 0 {
            isDirectory = true
            if let entries = fm.contentsOfDirectory(atPath: url.path) {
                for idx in 0..<entries.count() {
                    guard let e = entries.stringAt(idx).map({ String(cString: $0.utf8String()!) }) else { continue }
                    if let child = NSFileWrapper(url: url.appendingPathComponent(e), options: options, error: nil) {
                        child.preferredFilename = e
                        child.filename = e
                        fileWrappers[e] = child
                    }
                }
            }
        } else {
            isRegularFile = true
            regularFileContents = NSData(contentsOfFile: url.path).map { Data($0) } ?? Data()
        }
    }
    @objc public func addFileWrapper(_ child: NSFileWrapper) -> NSString {
        let name = child.preferredFilename ?? child.filename ?? "file\(fileWrappers.count)"
        fileWrappers[name] = child
        return NSString(utf8String: name)
    }
    @objc public func addRegularFileWithContents(_ contents: NSData, preferredFilename fileName: NSString) -> NSString {
        let name = String(cString: fileName.utf8String()!)
        let w = NSFileWrapper(regularFileWithContents: Data(contents))
        w.preferredFilename = name
        w.filename = name
        fileWrappers[name] = w
        return NSString(utf8String: name)
    }
    @objc public func removeFileWrapper(_ child: NSFileWrapper) {
        for (k, v) in fileWrappers where v === child { fileWrappers.removeValue(forKey: k) }
    }
    @objc public func childFileWrappers() -> NSDictionary? {
        if !isDirectory { return nil }
        let d = NSDictionary()
        for (k, v) in fileWrappers { d.setObject(v, forKey: NSString(utf8String: k)) }
        return d
    }
    public func fileWrappersValue() -> [String: NSFileWrapper] { return fileWrappers }
    @objc(matchesContentsOfURL:) public func matchesContentsOfNSURL(_ url: NSURL) -> Int32 {
        return matchesContentsOfURL(URL(url))
    }
    public func matchesContentsOfURL(_ url: URL) -> Int32 {
        if isRegularFile {
            guard let d = NSData(contentsOfFile: url.path) else { return 0 }
            return Data(d) == (regularFileContents ?? Data()) ? 1 : 0
        }
        if isDirectory {
            if url.path.withCString({ _dwP22IsDir($0) }) == 0 { return 0 }
            for (name, child) in fileWrappers {
                if child.matchesContentsOfURL(url.appendingPathComponent(name)) == 0 { return 0 }
            }
            return 1
        }
        return 0
    }
    public func read(from url: URL, options: Int) throws {
        let fm = NSFileManager.defaultManager()
        if url.path.withCString({ _dwP22IsDir($0) }) != 0 {
            isDirectory = true
            if let entries = fm.contentsOfDirectory(atPath: url.path) {
                for idx in 0..<entries.count() {
                    guard let e = entries.stringAt(idx).map({ String(cString: $0.utf8String()!) }) else { continue }
                    if let child = NSFileWrapper(url: url.appendingPathComponent(e), options: options, error: nil) {
                        child.preferredFilename = e
                        child.filename = e
                        fileWrappers[e] = child
                    }
                }
            }
        } else {
            isRegularFile = true
            regularFileContents = NSData(contentsOfFile: url.path).map { Data($0) } ?? Data()
        }
    }
    public func write(to url: URL, options: Int, originalContentsURL: URL?) throws {
        if isDirectory {
            var isDir: Int32 = 0
            url.path.withCString { _ = dw_fs_mkdir($0, 0o755) }
            for (name, w) in fileWrappers {
                try w.write(to: url.appendingPathComponent(name), options: options, originalContentsURL: nil)
            }
            _ = isDir
        } else if let d = regularFileContents {
            _ = d.ns.writeToFile(url.path)
        }
    }
    @objc public func serializedRepresentation() -> NSData? {
        return _dwP22SerializeWrapper(self)
    }
    @objc(initWithSerializedRepresentation:) public convenience init?(serializedRepresentation data: NSData) {
        self.init()
        _ = _dwP22DeserializeWrapper(self, Data(data))
    }
    public var isSymbolicLink: Bool { return symbolicLinkDestination != nil }
    public func symbolicLinkDestinationURL() -> URL? { return symbolicLinkDestination.map { URL(fileURLWithPath: $0) } }
}

@_silgen_name("dw_fs_is_dir")
func _dwP22IsDir(_ p: UnsafePointer<CChar>?) -> Int32

private func _dwP22SerializeWrapper(_ w: NSFileWrapper) -> NSData? {
    let d = NSMutableDictionary()
    d.setObject(NSNumber(int64: w.isDirectory ? 1 : 0), forKey: NSString(utf8String: "dir"))
    d.setObject(NSNumber(int64: w.isRegularFile ? 1 : 0), forKey: NSString(utf8String: "reg"))
    if let n = w.preferredFilename { d.setString(NSString(utf8String: "name"), NSString(utf8String: n)) }
    if let c = w.regularFileContents { d.setObject(c.ns, forKey: NSString(utf8String: "data")) }
    if let s = w.symbolicLinkDestination { d.setString(NSString(utf8String: "link"), NSString(utf8String: s)) }
    if w.isDirectory {
        let ch = NSMutableDictionary()
        for (k, v) in w.fileWrappers { if let sd = _dwP22SerializeWrapper(v) { ch.setObject(sd, forKey: NSString(utf8String: k)) } }
        d.setObject(ch, forKey: NSString(utf8String: "children"))
    }
    return NSPropertyListSerialization.data(withPropertyList: d, format: 100, options: 0, error: nil)
}
private func _dwP22DeserializeWrapper(_ w: NSFileWrapper, _ data: Data) -> Bool {
    guard let root = NSPropertyListSerialization.propertyList(with: data.ns, options: 0, format: nil, error: nil) as? NSDictionary else { return false }
    if let n = root.numberForKey(NSString(utf8String: "dir")) { w.isDirectory = n.intValue() != 0 }
    if let n = root.numberForKey(NSString(utf8String: "reg")) { w.isRegularFile = n.intValue() != 0 }
    if let s = root.stringForKey(NSString(utf8String: "name"))?.utf8String() {
        w.preferredFilename = String(cString: s); w.filename = w.preferredFilename
    }
    if let d = root.objectForKey(NSString(utf8String: "data")) as? NSData { w.regularFileContents = Data(d) }
    if let s = root.stringForKey(NSString(utf8String: "link"))?.utf8String() { w.symbolicLinkDestination = String(cString: s) }
    if let ch = root.objectForKey(NSString(utf8String: "children")) as? NSDictionary {
        let keys = ch.allKeys()
        for i in 0..<keys.count() {
            guard let k = keys.stringAt(i)?.utf8String(), let sub = ch.objectForKey(NSString(utf8String: k)) as? NSData else { continue }
            let child = NSFileWrapper()
            _ = _dwP22DeserializeWrapper(child, Data(sub))
            child.preferredFilename = String(cString: k)
            child.filename = String(cString: k)
            w.fileWrappers[String(cString: k)] = child
        }
    }
    return true
}

// ---- NSURLSession real HTTP path + configuration/cache --------------------

@_silgen_name("dw_net_available")
func _dwNetAvailable() -> Int32
@_silgen_name("dw_net_test_server_start")
func _dwNetTestServerStart() -> Int32
@_silgen_name("dw_net_http_request")
func _dwNetHttpRequest(_ url: UnsafePointer<CChar>?, _ method: UnsafePointer<CChar>?, _ body: UnsafePointer<UInt8>?, _ bodyLen: Int, _ out: UnsafeMutablePointer<NetHttpResult>) -> Int32
@_silgen_name("dw_net_http_request_raw")
func _dwNetHttpRequestRaw(_ url: UnsafePointer<CChar>?, _ method: UnsafePointer<CChar>?, _ body: UnsafePointer<UInt8>?, _ bodyLen: Int, _ out: UnsafeMutablePointer<UInt64>) -> Int32

public struct NetHttpResult {
    public var status: Int32 = 0
    public var body: UnsafeMutablePointer<UInt8>? = nil
    public var bodyLen: Int = 0
    public var headers: UnsafeMutablePointer<UInt8>? = nil
    public var headersLen: Int = 0
    public var error: Int32 = 0
}

func _p22Trim<S: StringProtocol>(_ s: S) -> String {
    var a = Array(s)
    while let f = a.first, f == " " || f == "\n" || f == "\r" || f == "\t" { a.removeFirst() }
    while let l = a.last, l == " " || l == "\n" || l == "\r" || l == "\t" { a.removeLast() }
    return String(a)
}

public func _dwNetHTTP(_ url: String, method: String, body: Data?) -> (status: Int, body: Data, headers: [String: String], error: Int) {
    var words = [UInt64](repeating: 0, count: 6)
    let bodyBytes = body?.bytes ?? []
    let rc = url.withCString { up in
        method.withCString { mp in
            bodyBytes.withUnsafeBufferPointer { bp in
                _dwNetHttpRequestRaw(up, mp, bp.count > 0 ? bp.baseAddress : nil, bp.count, &words)
            }
        }
    }
    let status = Int(words[0])
    let bodyPtr = UnsafeMutablePointer<UInt8>(bitPattern: UInt(words[1]))
    let bodyLen = Int(words[2])
    let hdrPtr = UnsafeMutablePointer<UInt8>(bitPattern: UInt(words[3]))
    let hdrLen = Int(words[4])
    let err = Int(Int64(bitPattern: words[5]))
    if rc != 0 {
        return (0, Data(), [:], err != 0 ? err : Int(rc))
    }
    var data = Data()
    if let p = bodyPtr, bodyLen > 0 {
        data = Data(NSData(bytes: p, count: bodyLen))
        _dwNetFree(p)
    }
    var headers: [String: String] = [:]
    if let p = hdrPtr, hdrLen > 0 {
        let bytes = Array(UnsafeBufferPointer(start: p, count: hdrLen))
        // Split on LF bytes (CRLF -> CR is stripped). CRLF is one Swift Character
        // grapheme, so parse at the byte level.
        var start = 0
        var first = true
        var i = 0
        while i <= bytes.count {
            if i == bytes.count || bytes[i] == 0x0a {
                var end = i
                if end > start && bytes[end - 1] == 0x0d { end -= 1 }
                if first { first = false } // skip status line
                else {
                    let lineBytes = Array(bytes[start..<end])
                    if let colon = lineBytes.firstIndex(of: 0x3a) {
                        let k = String(decoding: lineBytes[..<colon], as: UTF8.self).lowercased()
                        let v = _p22Trim(String(decoding: lineBytes[(colon + 1)...], as: UTF8.self))
                        headers[k] = v
                    }
                }
                start = i + 1
            }
            i += 1
        }
        _dwNetFree(p)
    }
    return (status, data, headers, 0)
}

@objc(NSURLCache)
public class NSURLCache: NSObject {
    public var memoryCapacity: Int = 512 * 1024
    public var diskCapacity: Int = 20 * 1024 * 1024
    private var store: [String: (Data, NSURLResponse)] = [:]
    private static let _shared: NSURLCache? = NSURLCache(memoryCapacity: 512 * 1024, diskCapacity: 20 * 1024 * 1024, diskPath: nil)
    public init(memoryCapacity: Int, diskCapacity: Int, diskPath: String?) {
        self.memoryCapacity = memoryCapacity
        self.diskCapacity = diskCapacity
        super.init()
    }
    @objc public class func sharedURLCache() -> NSURLCache { return _shared! }
    public func cachedResponse(for request: NSURLRequest) -> CachedURLResponse? {
        guard let u = request.url?.absoluteString().map({ String(cString: $0) }) else { return nil }
        guard let (d, r) = store[u] else { return nil }
        return CachedURLResponse(response: r, data: d)
    }
    public func storeCachedResponse(_ cachedResponse: CachedURLResponse, for request: NSURLRequest) {
        guard let u = request.url?.absoluteString().map({ String(cString: $0) }) else { return }
        store[u] = (cachedResponse.data, cachedResponse.response)
    }
    public func removeCachedResponse(for request: NSURLRequest) {
        if let u = request.url?.absoluteString().map({ String(cString: $0) }) { store.removeValue(forKey: u) }
    }
    public func removeAllCachedResponses() { store.removeAll() }
    @objc public func cachedResponseCount() -> Int { return store.count }
}

public struct CachedURLResponse {
    public var response: NSURLResponse
    public var data: Data
    public var userInfo: [AnyHashable: Any] = [:]
    public var storagePolicy: Int = 0
    public init(response: NSURLResponse, data: Data) { self.response = response; self.data = data }
}

@objc(NSURLSessionConfiguration)
public class NSURLSessionConfiguration: NSObject {
    public var requestCachePolicy: Int = 0
    public var timeoutIntervalForRequest: Double = 60.0
    public var timeoutIntervalForResource: Double = 604800.0
    public var HTTPAdditionalHeaders: [String: String] = [:]
    public var HTTPShouldSetCookies: Bool = true
    public var HTTPCookieAcceptPolicy: Int = 1
    public var HTTPMaximumConnectionsPerHost: Int = 6
    public var allowsCellularAccess: Bool = true
    public var waitsForConnectivity: Bool = false
    public var networkServiceType: Int = 0
    public var URLCache: NSURLCache? = nil
    public var URLCredentialStorage: Any? = nil
    public var HTTPCookieStorage: Any? = nil
    public var protocolClasses: [AnyClass] = []
    public var isDiscretionary: Bool = false
    public var sharedContainerIdentifier: String? = nil
    public override init() { super.init() }
    private static let _default: NSURLSessionConfiguration? = NSURLSessionConfiguration()
    private static let _ephemeral: NSURLSessionConfiguration? = NSURLSessionConfiguration()
    @objc public class func defaultSessionConfiguration() -> NSURLSessionConfiguration { return _default! }
    @objc public class func ephemeralSessionConfiguration() -> NSURLSessionConfiguration { return _ephemeral! }
    @objc public class func backgroundSessionConfigurationWithIdentifier(_ id: NSString) -> NSURLSessionConfiguration {
        let c = NSURLSessionConfiguration(); c.sharedContainerIdentifier = String(cString: id.utf8String()!); return c
    }
    @objc public func setHTTPAdditionalHeaders(_ h: NSDictionary?) {
        guard let h else { HTTPAdditionalHeaders = [:]; return }
        var out: [String: String] = [:]
        let keys = h.allKeys()
        for i in 0..<keys.count() {
            if let k = keys.stringAt(i)?.utf8String(), let v = h.stringForKey(NSString(utf8String: k))?.utf8String() {
                out[String(cString: k)] = String(cString: v)
            }
        }
        HTTPAdditionalHeaders = out
    }
    @objc public func setTimeoutIntervalForRequest(_ t: Double) { timeoutIntervalForRequest = t }
    @objc public func timeoutIntervalForRequestValue() -> Double { return timeoutIntervalForRequest }
    @objc public func setTimeoutIntervalForResource(_ t: Double) { timeoutIntervalForResource = t }
    @objc public func timeoutIntervalForResourceValue() -> Double { return timeoutIntervalForResource }
    @objc public func setURLCache(_ c: NSURLCache?) { URLCache = c }
}

@objc(NSURLCredential)
public class NSURLCredential: NSObject {
    public var user: String
    public var password: String
    public var persistence: Int
    public init(user: String, password: String, persistence: Int = 0) {
        self.user = user; self.password = password; self.persistence = persistence; super.init()
    }
    @objc public class func credentialWithUser(_ user: NSString, password: NSString, persistence: Int) -> NSURLCredential {
        return NSURLCredential(user: String(cString: user.utf8String()!), password: String(cString: password.utf8String()!), persistence: persistence)
    }
    @objc public func userValue() -> NSString { return NSString(utf8String: user) }
    @objc public func passwordValue() -> NSString { return NSString(utf8String: password) }
    @objc public func hasPassword() -> Int32 { return password.isEmpty ? 0 : 1 }
    @objc public func persistenceValue() -> Int { return persistence }
}

@objc(NSURLProtectionSpace)
public class NSURLProtectionSpace: NSObject {
    public var host: String
    public var port: Int
    public var realm: String?
    public var authenticationMethod: String
    public var isProxy: Bool
    public init(host: String, port: Int, realm: String?, authenticationMethod: String, isProxy: Bool) {
        self.host = host; self.port = port; self.realm = realm; self.authenticationMethod = authenticationMethod; self.isProxy = isProxy
        super.init()
    }
    @objc public func hostValue() -> NSString { return NSString(utf8String: host) }
    @objc public func portValue() -> Int { return port }
    @objc public func realmValue() -> NSString? { return realm.map { NSString(utf8String: $0) } }
    @objc public func authenticationMethodValue() -> NSString { return NSString(utf8String: authenticationMethod) }
    @objc public func isProxyValue() -> Int32 { return isProxy ? 1 : 0 }
}

@objc(NSURLAuthenticationChallenge)
public class NSURLAuthenticationChallenge: NSObject {
    public let protectionSpaceValue: NSURLProtectionSpace
    public let proposedCredential: NSURLCredential?
    public let previousFailureCount: Int
    public let failureResponse: NSURLResponse?
    public let error: Error?
    public let sender: AnyObject?
    public init(protectionSpace: NSURLProtectionSpace, proposedCredential: NSURLCredential?, previousFailureCount: Int, failureResponse: NSURLResponse?, error: Error?, sender: AnyObject?) {
        self.protectionSpaceValue = protectionSpace
        self.proposedCredential = proposedCredential
        self.previousFailureCount = previousFailureCount
        self.failureResponse = failureResponse
        self.error = error
        self.sender = sender
        super.init()
    }
    @objc public func protectionSpace() -> NSURLProtectionSpace { return protectionSpaceValue }
    @objc public func previousFailureCountValue() -> Int { return previousFailureCount }
}

// ---- NSKeyedArchiverDelegate / NSKeyedUnarchiverDelegate ---------------

public protocol NSKeyedArchiverDelegate: AnyObject {
    func archiver(_ archiver: NSKeyedArchiver, willEncode object: Any)
    func archiver(_ archiver: NSKeyedArchiver, didEncode object: Any?)
    func archiverDidFinish(_ archiver: NSKeyedArchiver)
    func archiverWillFinish(_ archiver: NSKeyedArchiver)
}
public extension NSKeyedArchiverDelegate {
    func archiver(_ archiver: NSKeyedArchiver, willEncode object: Any) {}
    func archiver(_ archiver: NSKeyedArchiver, didEncode object: Any?) {}
    func archiverDidFinish(_ archiver: NSKeyedArchiver) {}
    func archiverWillFinish(_ archiver: NSKeyedArchiver) {}
}
public protocol NSKeyedUnarchiverDelegate: AnyObject {
    func unarchiver(_ unarchiver: NSKeyedUnarchiver, cannotDecodeObjectOfClassName name: String, originalClasses classNames: [String]) -> AnyClass?
    func unarchiver(_ unarchiver: NSKeyedUnarchiver, didDecode object: Any?) -> Any?
    func unarchiverDidFinish(_ unarchiver: NSKeyedUnarchiver)
}
public extension NSKeyedUnarchiverDelegate {
    func unarchiver(_ unarchiver: NSKeyedUnarchiver, cannotDecodeObjectOfClassName name: String, originalClasses classNames: [String]) -> AnyClass? { return nil }
    func unarchiver(_ unarchiver: NSKeyedUnarchiver, didDecode object: Any?) -> Any? { return object }
    func unarchiverDidFinish(_ unarchiver: NSKeyedUnarchiver) {}
}

public extension NSKeyedArchiver {
    @objc func setDelegate(_ d: AnyObject?) { _p22ArchiverDelegate = d }
    @objc func delegateValue() -> AnyObject? { return _p22ArchiverDelegate }
}
public extension NSKeyedUnarchiver {
    @objc func setDelegate(_ d: AnyObject?) { _p22UnarchiverDelegate = d }
    @objc func delegateValue() -> AnyObject? { return _p22UnarchiverDelegate }
}
public var _p22ArchiverDelegate: AnyObject? = nil
public var _p22UnarchiverDelegate: AnyObject? = nil

func _p22ArchiverNotifyWillEncode(_ a: NSKeyedArchiver, _ o: Any) {
    if let d = _p22ArchiverDelegate as? NSKeyedArchiverDelegate { d.archiver(a, willEncode: o) }
}
func _p22ArchiverNotifyDidFinish(_ a: NSKeyedArchiver) {
    if let d = _p22ArchiverDelegate as? NSKeyedArchiverDelegate { d.archiverDidFinish(a) }
}

extension NSCharacterSet {
    @objc public class func whitespaceAndNewlineCharacterSet() -> NSCharacterSet {
        return NSCharacterSet(kind: 4)
    }
}

/// Root protocol of the Foundation/ObjC class hierarchy (Apple declares this
/// in ObjectiveC/Foundation).  Here it is a plain marker so Swift classes can
/// conform to delegate protocols without the ObjC runtime.
public protocol NSObjectProtocol: AnyObject {}

/// Swift Foundation's top-level `DateComponents` (same value type as
/// `Calendar.DateComponents`; Apple's Swift overlay exposes it at top level).
public typealias DateComponents = Calendar.DateComponents
