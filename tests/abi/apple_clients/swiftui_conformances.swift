// P27.3j: SwiftUI conformance/equality/hashing/CaseIterable Apple client.
import SwiftUI

@main
struct ConformanceMain {
    static func main() {
        print("CS", ColorScheme.allCases.count, ColorScheme.light == .dark, ColorScheme.light.hashValue != 0)
        print("CM", ContentMode.allCases.count, ContentMode.fit == .fill)
        print("TA", TextAlignment.allCases.count, TextAlignment.leading == .center)
        print("RC", RoundedCornerStyle.circular == .continuous, RoundedCornerStyle.circular.hashValue)
        print("AX", Axis.allCases.count, Axis.horizontal.rawValue, Axis.horizontal == .vertical)
        print("UX", UserInterfaceSizeClass.compact.hashValue != 0, UserInterfaceSizeClass.compact == .regular)
        print("VP", Visibility.allCases.count, Visibility.visible == .hidden)
        print("PR", Prominence.standard.hashValue, Prominence.standard == .increased)
        print("LD", LayoutDirection.allCases.count, LayoutDirection.leftToRight == .rightToLeft)
        print("CS2", ControlSize.allCases.count, ControlSize.regular == .small)
        print("DTS", DynamicTypeSize.allCases.count, DynamicTypeSize.large < .xLarge, DynamicTypeSize.large == .small)
        print("CSC", ContentSizeCategory.allCases.count, ContentSizeCategory.large.isAccessibilityCategory, ContentSizeCategory.large == .small)
        print("CSC2", ColorSchemeContrast.allCases.count, ColorSchemeContrast.standard == .increased)
        print("EDGE", Edge.allCases.count, Edge.top == .bottom, Edge.Set.all.isEmpty)
        print("AP", Angle(degrees: 90) == Angle(radians: 1.5707963267948966), Angle(degrees: 90).hashValue != 0, Angle(degrees: 90) < Angle(degrees: 180))
        print("SP", Spring(duration: 0.5, bounce: 0.2) == Spring(response: 0.5, dampingRatio: 0.8), Spring(duration: 0.5).hashValue)
        print("UC", UnitCurve.linear == UnitCurve.linear, UnitCurve.linear.hashValue != 0)
        print("EV", EventModifiers([.command, .shift]).rawValue)
        print("TX", Transaction().self)
        print("GR", Gradient(colors: [.red]).hashValue != 0)
        print("FL", FillStyle() == FillStyle(), StrokeStyle() == StrokeStyle())
        print("COL", Color.red == Color.blue, Color.red.hashValue != 0)
        print("FONT", Font.body == Font.body, Font.body.hashValue != 0)
        print("AN", Animation.linear == Animation.easeIn, Animation.linear.hashValue != 0)
        print("TR", type(of: AnyTransition.opacity.combined(with: .slide)))
        print("UTC", Text.TruncationMode.tail == .head)
        print("IS", Image.Scale.small == .medium)
        print("CF", ContentTransition.opacity == .identity)
        print("AL", Alignment.center == Alignment.leading, Alignment.center.horizontal, Alignment.center.vertical)
        print("HA", HorizontalAlignment.leading == .trailing, HorizontalAlignment.leading.key)
        print("UA", UnitPoint.center == .zero, UnitPoint.center.hashValue != 0)
        print("FILL", FillStyle(eoFill: true) == FillStyle())
        print("UNB", UnevenRoundedRectangle(topLeadingRadius: 4).cornerRadii.topLeading)
        print("RAD", RectangleCornerRadii(topLeading: 1) == RectangleCornerRadii(topLeading: 1))
        print("SHADOW", ShadowStyle.drop(color: .black, radius: 2) == ShadowStyle.drop(color: .black, radius: 2))
        print("DONE")
    }
}
