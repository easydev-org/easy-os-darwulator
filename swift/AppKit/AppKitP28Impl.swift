// P27.6: real implementations for AppKit surface entry points that wrap the
// existing working primitives. The generated stub file drops these
// declarations (generator skip list) so they are defined only once.
import Foundation

public extension NSBezierPath {
    convenience init(rect: NSRect) {
        self.init()
        self.appendRect(rect)
    }
    convenience init(ovalIn rect: NSRect) {
        self.init()
        self.appendOval(in: rect)
    }
    convenience init(ovalInRect rect: NSRect) {
        self.init()
        self.appendOval(in: rect)
    }
    convenience init(roundedRect rect: NSRect, xRadius: CGFloat, yRadius: CGFloat) {
        self.init()
        self.appendRoundedRect(rect, xRadius: xRadius, yRadius: yRadius)
    }
    convenience init(cgPath: CGPath) {
        self.init()
        for e in cgPath.elements {
            switch e.type {
            case .moveToPoint: self.move(to: e.points[0])
            case .addLineToPoint: self.line(to: e.points[0])
            case .addQuadCurveToPoint: self.curve(to: e.points[1], controlPoint1: e.points[0], controlPoint2: e.points[0])
            case .addCurveToPoint: self.curve(to: e.points[2], controlPoint1: e.points[0], controlPoint2: e.points[1])
            case .closeSubpath: self.close()
            }
        }
    }
    convenience init(CGPath cgPath: CGPath) {
        self.init(cgPath: cgPath)
    }
    var bounds: NSRect {
        var r = NSRect.null
        for (_, pts) in elements {
            for p in pts { r = r.union(NSRect(x: p.x, y: p.y, width: 0, height: 0)) }
        }
        return r.isNull ? .zero : r
    }
    var cgPath: CGPath {
        get {
            let path = CGMutablePath()
            for (kind, pts) in elements {
                switch kind {
                case "move": path.move(to: pts[0])
                case "line": path.addLine(to: pts[0])
                case "curve": path.addCurve(to: pts[0], control1: pts[1], control2: pts[2])
                case "close": path.closeSubpath()
                case "rect": path.addRect(CGRect(x: pts[0].x, y: pts[0].y, width: pts[1].x - pts[0].x, height: pts[1].y - pts[0].y))
                case "oval": path.addEllipse(in: CGRect(x: pts[0].x, y: pts[0].y, width: pts[1].x - pts[0].x, height: pts[1].y - pts[0].y))
                case "roundedRect": path.addRoundedRect(in: CGRect(x: pts[0].x, y: pts[0].y, width: pts[1].x - pts[0].x, height: pts[1].y - pts[0].y), cornerWidth: pts[2].x, cornerHeight: pts[2].y)
                default: break
                }
            }
            return path
        }
        set { self.removeAllPoints() }
    }
}

public extension NSAlert {
    func addButton(withTitle title: String) -> NSButton {
        let b = NSButton.buttonWithTitle(title, target: nil, action: nil)
        buttons.append(b)
        return b
    }
}

// P27.10w: NSTextContentType (AppKit top-level type missing from the surface).

public struct NSTextContentType: RawRepresentable, Hashable, Sendable, ExpressibleByStringLiteral {
    public var rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public init(_ rawValue: String) { self.rawValue = rawValue }
    public init(stringLiteral value: String) { self.rawValue = value }
    public func hash(into hasher: inout Hasher) { hasher.combine(rawValue) }
    public var hashValue: Int { return rawValue.hashValue }
    public static let URL = NSTextContentType(rawValue: "NSURL")
    public static let addressCity = NSTextContentType(rawValue: "addressCity")
    public static let addressCityAndState = NSTextContentType(rawValue: "addressCityAndState")
    public static let addressState = NSTextContentType(rawValue: "addressState")
    public static let birthdate = NSTextContentType(rawValue: "birthdate")
    public static let birthdateDay = NSTextContentType(rawValue: "birthdateDay")
    public static let birthdateMonth = NSTextContentType(rawValue: "birthdateMonth")
    public static let birthdateYear = NSTextContentType(rawValue: "birthdateYear")
    public static let countryName = NSTextContentType(rawValue: "countryName")
    public static let creditCardExpiration = NSTextContentType(rawValue: "creditCardExpiration")
    public static let creditCardExpirationMonth = NSTextContentType(rawValue: "creditCardExpirationMonth")
    public static let creditCardExpirationYear = NSTextContentType(rawValue: "creditCardExpirationYear")
    public static let creditCardFamilyName = NSTextContentType(rawValue: "creditCardFamilyName")
    public static let creditCardGivenName = NSTextContentType(rawValue: "creditCardGivenName")
    public static let creditCardMiddleName = NSTextContentType(rawValue: "creditCardMiddleName")
    public static let creditCardName = NSTextContentType(rawValue: "creditCardName")
    public static let creditCardNumber = NSTextContentType(rawValue: "creditCardNumber")
    public static let creditCardSecurityCode = NSTextContentType(rawValue: "creditCardSecurityCode")
    public static let creditCardType = NSTextContentType(rawValue: "creditCardType")
    public static let dateTime = NSTextContentType(rawValue: "dateTime")
    public static let emailAddress = NSTextContentType(rawValue: "emailAddress")
    public static let familyName = NSTextContentType(rawValue: "familyName")
    public static let flightNumber = NSTextContentType(rawValue: "flightNumber")
    public static let fullStreetAddress = NSTextContentType(rawValue: "fullStreetAddress")
    public static let givenName = NSTextContentType(rawValue: "givenName")
    public static let jobTitle = NSTextContentType(rawValue: "jobTitle")
    public static let location = NSTextContentType(rawValue: "location")
    public static let middleName = NSTextContentType(rawValue: "middleName")
    public static let name = NSTextContentType(rawValue: "name")
    public static let namePrefix = NSTextContentType(rawValue: "namePrefix")
    public static let nameSuffix = NSTextContentType(rawValue: "nameSuffix")
    public static let newPassword = NSTextContentType(rawValue: "newPassword")
    public static let nickname = NSTextContentType(rawValue: "nickname")
    public static let oneTimeCode = NSTextContentType(rawValue: "oneTimeCode")
    public static let organizationName = NSTextContentType(rawValue: "organizationName")
    public static let password = NSTextContentType(rawValue: "password")
    public static let postalCode = NSTextContentType(rawValue: "postalCode")
    public static let shipmentTrackingNumber = NSTextContentType(rawValue: "shipmentTrackingNumber")
    public static let streetAddressLine1 = NSTextContentType(rawValue: "streetAddressLine1")
    public static let streetAddressLine2 = NSTextContentType(rawValue: "streetAddressLine2")
    public static let sublocality = NSTextContentType(rawValue: "sublocality")
    public static let telephoneNumber = NSTextContentType(rawValue: "telephoneNumber")
    public static let username = NSTextContentType(rawValue: "username")
}
