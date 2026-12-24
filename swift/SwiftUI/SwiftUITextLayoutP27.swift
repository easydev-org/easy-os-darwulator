// P27.3z+9: full Text.Layout family + SystemFormatStyle date/timer format styles.

extension Text {
    public struct Layout: RandomAccessCollection, Equatable {
        public var isTruncated: Bool = false
        public var startIndex: Int { return 0 }
        public var endIndex: Int { return 0 }
        public subscript(index: Int) -> Text.Layout.Line { return Text.Layout.Line() }
        public static func == (a: Text.Layout, b: Text.Layout) -> Bool { return true }
        public typealias Element = Text.Layout.Line
        public typealias Index = Int
        public typealias Indices = Range<Int>
        public typealias Iterator = IndexingIterator<Text.Layout>
        public typealias SubSequence = Slice<Text.Layout>
        public init() {}

        @frozen public struct CharacterIndex: Comparable, Hashable, Strideable, Sendable {
            @usableFromInline var offset: Int
            public init(_ offset: Int = 0) { self.offset = offset }
            @_alwaysEmitIntoClient public static func < (lhs: Text.Layout.CharacterIndex, rhs: Text.Layout.CharacterIndex) -> Bool {
                return lhs.offset < rhs.offset
            }
            @_alwaysEmitIntoClient public static func == (a: Text.Layout.CharacterIndex, b: Text.Layout.CharacterIndex) -> Bool {
                return a.offset == b.offset
            }
            @_alwaysEmitIntoClient public static func <= (a: Text.Layout.CharacterIndex, b: Text.Layout.CharacterIndex) -> Bool {
                return a.offset <= b.offset
            }
            @_alwaysEmitIntoClient public static func > (a: Text.Layout.CharacterIndex, b: Text.Layout.CharacterIndex) -> Bool {
                return a.offset > b.offset
            }
            @_alwaysEmitIntoClient public static func >= (a: Text.Layout.CharacterIndex, b: Text.Layout.CharacterIndex) -> Bool {
                return a.offset >= b.offset
            }
            @_alwaysEmitIntoClient public static prefix func ... (minimum: Text.Layout.CharacterIndex) -> PartialRangeThrough<Text.Layout.CharacterIndex> {
                return PartialRangeThrough(minimum)
            }
            @_alwaysEmitIntoClient public static func ... (minimum: Text.Layout.CharacterIndex, maximum: Text.Layout.CharacterIndex) -> ClosedRange<Text.Layout.CharacterIndex> {
                return ClosedRange(uncheckedBounds: (minimum, maximum))
            }
            @_alwaysEmitIntoClient public static prefix func ..< (maximum: Text.Layout.CharacterIndex) -> PartialRangeUpTo<Text.Layout.CharacterIndex> {
                return PartialRangeUpTo(maximum)
            }
            @_alwaysEmitIntoClient public static func ..< (minimum: Text.Layout.CharacterIndex, maximum: Text.Layout.CharacterIndex) -> Range<Text.Layout.CharacterIndex> {
                return Range(uncheckedBounds: (minimum, maximum))
            }
            @_alwaysEmitIntoClient public func advanced(by n: Int) -> Text.Layout.CharacterIndex {
                return CharacterIndex(offset + n)
            }
            @_alwaysEmitIntoClient public func distance(to other: Text.Layout.CharacterIndex) -> Int {
                return other.offset - offset
            }
            public func hash(into hasher: inout Hasher) { hasher.combine(offset) }
            public typealias Stride = Int
            public var hashValue: Int { return offset.hashValue }
        }

        @frozen public struct TypographicBounds: Equatable, Sendable {
            public var origin: CGPoint
            public var width: CGFloat
            public var ascent: CGFloat
            public var descent: CGFloat
            public var leading: CGFloat
            @_alwaysEmitIntoClient public init() {
                origin = .zero; width = 0; ascent = 0; descent = 0; leading = 0
            }
            public init(origin: CGPoint = .zero, width: CGFloat = 0, ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0) {
                self.origin = origin; self.width = width; self.ascent = ascent; self.descent = descent; self.leading = leading
            }
            public var rect: CGRect {
                return CGRect(x: origin.x, y: origin.y - ascent, width: width, height: ascent + descent)
            }
            public static func == (a: Text.Layout.TypographicBounds, b: Text.Layout.TypographicBounds) -> Bool {
                return a.origin == b.origin && a.width == b.width && a.ascent == b.ascent && a.descent == b.descent && a.leading == b.leading
            }
        }

        public struct Line: RandomAccessCollection, Equatable {
            public var origin: CGPoint = .zero
            public var startIndex: Int { return 0 }
            public var endIndex: Int { return 0 }
            public subscript(index: Int) -> Text.Layout.Run { return Text.Layout.Run() }
            public var typographicBounds: Text.Layout.TypographicBounds { return Text.Layout.TypographicBounds() }
            public static func == (lhs: Text.Layout.Line, rhs: Text.Layout.Line) -> Bool { return true }
            public typealias Element = Text.Layout.Run
            public typealias Index = Int
            public typealias Indices = Range<Int>
            public typealias Iterator = IndexingIterator<Text.Layout.Line>
            public typealias SubSequence = Slice<Text.Layout.Line>
            public init() {}
        }

        public struct Run: RandomAccessCollection, Equatable {
            public var startIndex: Int { return 0 }
            public var endIndex: Int { return 0 }
            public subscript(index: Int) -> Text.Layout.RunSlice { return Text.Layout.RunSlice(run: self, indices: 0..<0) }
            public subscript(bounds: Range<Int>) -> Text.Layout.RunSlice { return Text.Layout.RunSlice(run: self, indices: bounds) }
            public subscript<T: TextAttribute>(key: T.Type) -> T? { return nil }
            public var layoutDirection: LayoutDirection { return .leftToRight }
            public var typographicBounds: Text.Layout.TypographicBounds { return Text.Layout.TypographicBounds() }
            public var characterIndices: [Text.Layout.CharacterIndex] { return [] }
            public static func == (lhs: Text.Layout.Run, rhs: Text.Layout.Run) -> Bool { return true }
            public typealias Element = Text.Layout.RunSlice
            public typealias Index = Int
            public typealias Indices = Range<Int>
            public typealias Iterator = IndexingIterator<Text.Layout.Run>
            public typealias SubSequence = Text.Layout.RunSlice
            public init() {}
        }

        public struct RunSlice: RandomAccessCollection, Equatable {
            public var run: Text.Layout.Run
            public var indices: Range<Int>
            public init(run: Text.Layout.Run, indices: Range<Int>) { self.run = run; self.indices = indices }
            public var startIndex: Int { return indices.lowerBound }
            public var endIndex: Int { return indices.upperBound }
            public subscript(index: Int) -> Text.Layout.RunSlice { return self }
            public subscript(bounds: Range<Int>) -> Text.Layout.RunSlice { return RunSlice(run: run, indices: bounds) }
            public subscript<T: TextAttribute>(key: T.Type) -> T? { return nil }
            public var typographicBounds: Text.Layout.TypographicBounds { return run.typographicBounds }
            public var characterIndices: [Text.Layout.CharacterIndex] { return run.characterIndices }
            public static func == (a: Text.Layout.RunSlice, b: Text.Layout.RunSlice) -> Bool {
                return a.indices == b.indices
            }
            public typealias Element = Text.Layout.RunSlice
            public typealias Index = Int
            public typealias Indices = Range<Int>
            public typealias Iterator = IndexingIterator<Text.Layout.RunSlice>
            public typealias SubSequence = Text.Layout.RunSlice
        }
    }

    public struct LayoutKey: PreferenceKey, Sendable {
        public struct AnchoredLayout: Equatable {
            public var layout: Text.Layout
            public var origin: Anchor<CGPoint>
            public init(layout: Text.Layout = Text.Layout(), origin: Anchor<CGPoint> = Anchor<CGPoint>(.zero)) {
                self.layout = layout; self.origin = origin
            }
            public static func == (a: Text.LayoutKey.AnchoredLayout, b: Text.LayoutKey.AnchoredLayout) -> Bool {
                return a.layout == b.layout
            }
        }
        public typealias Value = [Text.LayoutKey.AnchoredLayout]
        public static var defaultValue: Text.LayoutKey.Value { return [] }
        public static func reduce(value: inout Text.LayoutKey.Value, nextValue: () -> Text.LayoutKey.Value) {
            value.append(contentsOf: nextValue())
        }
    }
}

extension Text.Layout {
    @frozen public struct DrawingOptions: OptionSet, Sendable {
        public let rawValue: UInt32
        @_alwaysEmitIntoClient public init(rawValue: UInt32) { self.rawValue = rawValue }
        @_alwaysEmitIntoClient public static var disablesSubpixelQuantization: Text.Layout.DrawingOptions {
            return DrawingOptions(rawValue: 1 << 0)
        }
        public typealias ArrayLiteralElement = Text.Layout.DrawingOptions
        public typealias Element = Text.Layout.DrawingOptions
        public typealias RawValue = UInt32
    }
}

// ---- SystemFormatStyle -----------------------------------------------------

public typealias AttributedString = NSAttributedString

extension SystemFormatStyle {
    public struct DateReference: Sendable, Equatable {
        public init(to date: Date, allowedFields: Set<AnyHashable> = [], maxFieldCount: Int = 2, thresholdField: AnyHashable = 0) {}
        public func calendar(_ calendar: Calendar) -> SystemFormatStyle.DateReference { return self }
        public func format(_ referenceDate: Date) -> AttributedString { return NSAttributedString(string: "\(referenceDate)") }
        public func locale(_ locale: Locale) -> SystemFormatStyle.DateReference { return self }
        public func hash(into hasher: inout Hasher) {}
        public static func == (a: SystemFormatStyle.DateReference, b: SystemFormatStyle.DateReference) -> Bool { return true }
        public typealias FormatInput = Date
        public typealias FormatOutput = AttributedString
        public func discreteInput(before referenceDate: Date) -> Date? { return nil }
        public func discreteInput(after referenceDate: Date) -> Date? { return nil }
        public func input(before referenceDate: Date) -> Date? { return nil }
        public func input(after referenceDate: Date) -> Date? { return nil }
        public static func reference(to date: Date, allowedFields: Set<AnyHashable> = [], maxFieldCount: Int = 2, thresholdField: AnyHashable = 0) -> Self {
            return Self(to: date, allowedFields: allowedFields, maxFieldCount: maxFieldCount, thresholdField: thresholdField)
        }
    }

    public struct DateOffset: Sendable, Equatable {
        public init(to anchor: Date, allowedFields: Set<AnyHashable> = [], maxFieldCount: Int = 2, sign: Any = 0) {}
        public func calendar(_ calendar: Calendar) -> SystemFormatStyle.DateOffset { return self }
        public func format(_ destDate: Date) -> AttributedString { return NSAttributedString(string: "\(destDate)") }
        public func locale(_ locale: Locale) -> SystemFormatStyle.DateOffset { return self }
        public func hash(into hasher: inout Hasher) {}
        public static func == (a: SystemFormatStyle.DateOffset, b: SystemFormatStyle.DateOffset) -> Bool { return true }
        public typealias FormatInput = Date
        public typealias FormatOutput = AttributedString
        public func discreteInput(before referenceDate: Date) -> Date? { return nil }
        public func discreteInput(after referenceDate: Date) -> Date? { return nil }
    }

    public struct Stopwatch: Sendable, Equatable {
        public init(startingAt startDate: Date, showsHours: Bool = true, maxFieldCount: Int = 3, maxPrecision: Any = 0) {}
        public func format(_ destDate: Date) -> AttributedString { return NSAttributedString(string: "\(destDate)") }
        public func locale(_ locale: Locale) -> SystemFormatStyle.Stopwatch { return self }
        public func hash(into hasher: inout Hasher) {}
        public static func == (a: SystemFormatStyle.Stopwatch, b: SystemFormatStyle.Stopwatch) -> Bool { return true }
        public typealias FormatInput = Date
        public typealias FormatOutput = AttributedString
        public func discreteInput(before referenceDate: Date) -> Date? { return nil }
        public func discreteInput(after referenceDate: Date) -> Date? { return nil }
        public static func stopwatch(startingAt startDate: Date, showsHours: Bool = true, maxFieldCount: Int = 3, maxPrecision: Any = 0) -> Self {
            return Self(startingAt: startDate, showsHours: showsHours, maxFieldCount: maxFieldCount, maxPrecision: maxPrecision)
        }
    }

    public struct Timer: Sendable, Equatable {
        public init(countingUpIn upInterval: ClosedRange<Date>? = nil, countingDownIn downInterval: ClosedRange<Date>? = nil, showsHours: Bool = true, maxFieldCount: Int = 3, maxPrecision: Any = 0) {}
        public func format(_ destDate: Date) -> AttributedString { return NSAttributedString(string: "\(destDate)") }
        public func locale(_ locale: Locale) -> SystemFormatStyle.Timer { return self }
        public func hash(into hasher: inout Hasher) {}
        public static func == (a: SystemFormatStyle.Timer, b: SystemFormatStyle.Timer) -> Bool { return true }
        public typealias FormatInput = Date
        public typealias FormatOutput = AttributedString
        public func discreteInput(before referenceDate: Date) -> Date? { return nil }
        public func discreteInput(after referenceDate: Date) -> Date? { return nil }
        public static func timer(countingDownIn interval: ClosedRange<Date>, showsHours: Bool = true, maxFieldCount: Int = 3, maxPrecision: Any = 0) -> Self {
            return Self(countingDownIn: interval, showsHours: showsHours, maxFieldCount: maxFieldCount, maxPrecision: maxPrecision)
        }
        public static func timer(countingUpIn interval: ClosedRange<Date>, showsHours: Bool = true, maxFieldCount: Int = 3, maxPrecision: Any = 0) -> Self {
            return Self(countingUpIn: interval, showsHours: showsHours, maxFieldCount: maxFieldCount, maxPrecision: maxPrecision)
        }
    }
}

extension SystemFormatStyle.DateReference {
    public static func currency(code: String) -> Self { return Self(to: Date()) }
    public static func list(memberStyle: Any, type: Any, width: Any) -> Self { return Self(to: Date()) }
    public static func list(type: Any, width: Any) -> Self { return Self(to: Date()) }
    public static func measurement(width: Any, usage: Any, hidesScaleName: Bool, numberFormatStyle: Any) -> Self { return Self(to: Date()) }
    public static func measurement(width: Any, usage: Any, numberFormatStyle: Any) -> Self { return Self(to: Date()) }
}
extension SystemFormatStyle.DateOffset {
    public static func currency(code: String) -> Self { return Self(to: Date()) }
    public static func list(memberStyle: Any, type: Any, width: Any) -> Self { return Self(to: Date()) }
    public static func list(type: Any, width: Any) -> Self { return Self(to: Date()) }
    public static func measurement(width: Any, usage: Any, hidesScaleName: Bool, numberFormatStyle: Any) -> Self { return Self(to: Date()) }
    public static func measurement(width: Any, usage: Any, numberFormatStyle: Any) -> Self { return Self(to: Date()) }
}
extension SystemFormatStyle.Stopwatch {
    public static func currency(code: String) -> Self { return Self(startingAt: Date()) }
    public static func list(memberStyle: Any, type: Any, width: Any) -> Self { return Self(startingAt: Date()) }
    public static func list(type: Any, width: Any) -> Self { return Self(startingAt: Date()) }
    public static func measurement(width: Any, usage: Any, hidesScaleName: Bool, numberFormatStyle: Any) -> Self { return Self(startingAt: Date()) }
    public static func measurement(width: Any, usage: Any, numberFormatStyle: Any) -> Self { return Self(startingAt: Date()) }
}
extension SystemFormatStyle.Timer {
    public static func currency(code: String) -> Self { return Self() }
    public static func list(memberStyle: Any, type: Any, width: Any) -> Self { return Self() }
    public static func list(type: Any, width: Any) -> Self { return Self() }
    public static func measurement(width: Any, usage: Any, hidesScaleName: Bool, numberFormatStyle: Any) -> Self { return Self() }
    public static func measurement(width: Any, usage: Any, numberFormatStyle: Any) -> Self { return Self() }
}
