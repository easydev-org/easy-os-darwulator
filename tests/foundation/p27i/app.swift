import Foundation

@main
struct P27I {
    static func main() {
        // ---- generated Apple-surface Foundation types are present at compile time ----
        let types: [Any.Type] = [
            ByteCountFormatStyle.self, ByteCountFormatStyle.Units.self, ByteCountFormatStyle.Style.self,
            UnitInformationStorage.self, UnitEnergy.self, UnitPressure.self, UnitSpeed.self,
            PersonNameComponents.self, PersonNameComponents.FormatStyle.self,
            StringStyle.self, CurrencyFormatStyleConfiguration.self,
            NumberFormatStyleConfiguration.self, DescriptiveNumberFormatConfiguration.self,
            FormatStyleCapitalizationContext.self, URLCredentialStorage.self,
            URLSessionTaskTransactionMetrics.self,
            IntegerFormatStyle.self, FloatingPointFormatStyle.self,
            Decimal.FormatStyle.self, Decimal.FormatStyle.Currency.self, Decimal.FormatStyle.Percent.self,
            Date.FormatStyle.self, Date.ISO8601FormatStyle.self, Date.RelativeFormatStyle.self,
            Date.VerbatimFormatStyle.self, Date.IntervalFormatStyle.self,
            Date.AnchoredRelativeFormatStyle.self, Date.ComponentsFormatStyle.self,
            URL.FormatStyle.self, URL.ParseStrategy.self,
            Locale.LanguageCode.self, Locale.LanguageCode.IdentifierType.self,
            Locale.Region.self, Locale.Language.self, Locale.Script.self,
            Calendar.RecurrenceRule.self, Calendar.MatchingPolicy.self,
            CocoaError.Code.self, URLError.Code.self, POSIXError.Code.self,
            AttributedString.Index.self, AttributedString.CharacterView.self,
            AttributedString.UnicodeScalarView.self, AttributedString.AttributeInvalidationCondition.self,
            AttributedString.AttributeMergePolicy.self, AttributedString.AttributeRunBoundaries.self,
            AttributedString.FormattingOptions.self, AttributedString.InterpolationOptions.self,
            AttributedString.MarkdownParsingOptions.self, AttributedString.MarkdownSourcePosition.self,
            AttributeScopes.FoundationAttributes.self,
            AffineTransform.self, NSFastEnumerationIterator.self, NSIndexSetIterator.self,
            NSAppleEventDescriptor.self, NSFileCoordinator.self, NSOrthography.self,
            NSRegularExpression.Options.self,
            NSURLRequest.Attribution.self, NSURLRequest.CachePolicy.self,
            NSURLRequest.NetworkServiceType.self,
            NSData.Base64DecodingOptions.self, NSData.Base64EncodingOptions.self,
            NSData.CompressionAlgorithm.self, NSData.ReadingOptions.self,
            NSData.SearchOptions.self, NSData.WritingOptions.self,
            NSString.CompareOptions.self, NSString.EnumerationOptions.self,
            NSString.EncodingConversionOptions.self,
            FileManager.DirectoryEnumerationOptions.self, FileManager.SearchPathDomainMask.self,
            FileManager.URLRelationship.self, FileManager.UnmountOptions.self,
            URLResourceKey.self, URLResourceValues.self,
            URLSession.AuthChallengeDisposition.self,
            Notification.Name.self, NotificationCenter.Notifications.self,
            RunLoop.Mode.self, RunLoop.SchedulerOptions.self,
            Timer.TimerPublisher.self,
            JSONSerialization.ReadingOptions.self, JSONSerialization.WritingOptions.self,
            PropertyListSerialization.PropertyListFormat.self,
            MeasurementFormatter.UnitOptions.self,
        ]
        print("types=\(types.count)")

        // ---- Foundation value types & formatters (real behaviour) ----
        let d = Date(timeIntervalSince1970: 0)
        print("date=\(d.timeIntervalSince1970) iso=\(ISO8601DateFormatter().string(from: d))")

        let loc = Locale(identifier: "en_US")
        print("locale=\(loc.identifier) lang=\(Locale.LanguageCode.english.identifier)")

        let dec = Decimal()
        print("decimal=\(dec.description)")

        let url = URL(string: "https://example.com/a/b?x=1")!
        print("url=\(url.absoluteString) path=\(url.path)")

        let data = Data([1, 2, 3])
        print("data=\(data.count)")

        let str = NSString(utf8String: "Hello")
        print("str=\(String(cString: str.utf8String()!)) len=\(str.length())")

        // ---- collection conformances ----
        let arr = NSArray()
        arr.addObject(NSString(utf8String: "a"))
        arr.addObject(NSString(utf8String: "b"))
        var n = 0
        for _ in arr { n += 1 }
        print("arr=\(arr.count()) seq=\(n) sub=\(arr.objectAt(0) != nil)")

        let dict = NSMutableDictionary()
        dict.setObject(NSString(utf8String: "v"), forKey: NSString(utf8String: "k"))
        print("dict=\(dict.count()) keys=\(dict.allKeys().count())")

        let set = NSMutableSet()
        set.addObject(NSString(utf8String: "x"))
        set.addObject(NSString(utf8String: "y"))
        print("set=\(set.count()) objects=\(set.allObjects().count())")

        let idx = IndexSet(integersIn: 1..<4)
        print("indexset=\(idx.count)")

        // ---- error codes ----
        print("cocoa=\(CocoaError.Code.fileNoSuchFile.rawValue)")

        // ---- notifications ----
        let center = NSNotificationCenter.defaultCenter()
        var fired = 0
        let tok = center.addObserverForName(NSString(utf8String: "p27i"), object: nil, queue: nil) { _ in fired += 1 }
        center.postNotificationName(NSString(utf8String: "p27i"), object: nil)
        center.removeObserver(tok)
        print("notify=\(fired)")

        // ---- strings / numbers ----
        let num = NSNumber(int64: 42)
        print("num=\(num.intValue()) dbl=\(NSNumber(double: 2.5).doubleValue())")

        // ---- collections iteration (Array/Set/Dictionary conformances) ----
        let aset = NSSet()
        var sc = 0
        for _ in aset { sc += 1 }
        print("setseq=\(sc)")

        print("P27I_TEST_DONE")
    }
}
