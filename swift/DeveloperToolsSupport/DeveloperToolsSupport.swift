// P27.3z+22: DeveloperToolsSupport module (ImageResource/ColorResource).
// Apple's SwiftUI `image:` initializers take DeveloperToolsSupport.ImageResource.
import Foundation

public struct ImageResource: Hashable, Sendable {
    public var name: String
    public var bundle: Bundle?
    public init(name: String, bundle: Bundle? = nil) { self.name = name; self.bundle = bundle }
    public init(_ name: String) { self.name = name; self.bundle = nil }
    public func hash(into hasher: inout Hasher) { hasher.combine(name) }
    public var hashValue: Int { return name.hashValue }
    public static func == (a: ImageResource, b: ImageResource) -> Bool { return a.name == b.name }
}

public struct ColorResource: Hashable, Sendable {
    public var name: String
    public var bundle: Bundle?
    public init(name: String, bundle: Bundle? = nil) { self.name = name; self.bundle = bundle }
    public func hash(into hasher: inout Hasher) { hasher.combine(name) }
    public var hashValue: Int { return name.hashValue }
    public static func == (a: ColorResource, b: ColorResource) -> Bool { return a.name == b.name }
}

// P27.33: Preview support types (Apple declares these in DeveloperToolsSupport).
public enum Preview {
    public struct ViewTraits { public init() {} }
}

public struct PreviewTrait<T> {
    public init() {}
    public init(_ traits: PreviewTrait<T>...) {}
}

@resultBuilder public struct PreviewMacroBodyBuilder<Content> {
    public static func buildBlock(_ content: Content) -> Content { content }
}
