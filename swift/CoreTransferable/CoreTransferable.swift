// Minimal CoreTransferable module (Apple module name `CoreTransferable`).
// Provides the Transferable / TransferRepresentation protocols so SwiftUI's
// `Image: Transferable` conformance mangles as
// `$s7SwiftUI5ImageV16CoreTransferable0E0AAMc` like the Apple SDK.
@_exported import Foundation
@_exported import UniformTypeIdentifiers

public enum TransferRepresentationVisibility: Sendable, Equatable {
    case all, ownProcess
    public static let team = TransferRepresentationVisibility.all
    public static let group = TransferRepresentationVisibility.all
}

public protocol TransferRepresentation<Item>: Sendable {
    associatedtype Item: Transferable
    associatedtype Body: TransferRepresentation
    @TransferRepresentationBuilder<Self.Item> var body: Self.Body { get }
}

public protocol Transferable {
    associatedtype Representation: TransferRepresentation
    @TransferRepresentationBuilder<Self> static var transferRepresentation: Self.Representation { get }
}

@resultBuilder public struct TransferRepresentationBuilder<Item: Transferable> {
    public static func buildBlock<Content: TransferRepresentation>(_ content: Content) -> Content where Content.Item == Item { return content }
    public static func buildBlock() -> Never { fatalError() }
}

public struct ProxyRepresentation<Item: Transferable, Proxy: Transferable>: TransferRepresentation {
    public typealias Body = ProxyRepresentation<Item, Proxy>
    public var body: ProxyRepresentation<Item, Proxy> { return self }
    public init(exporting: @escaping (Item) throws -> Proxy, importing: @escaping (Proxy) throws -> Item) {}
}

public struct StringTransfer: TransferRepresentation {
    public typealias Item = String
    public typealias Body = StringTransfer
    public var body: StringTransfer { return self }
    public init() {}
}
extension String: Transferable {
    public static var transferRepresentation: some TransferRepresentation { return StringTransfer() }
}

public struct CodableRepresentation<Item: Codable & Transferable>: TransferRepresentation {
    public typealias Body = CodableRepresentation<Item>
    public var body: CodableRepresentation<Item> { return self }
    public init(contentType: UTType, encoder: JSONEncoder, decoder: JSONDecoder) {}
}

public struct DataRepresentation<Item: Transferable>: TransferRepresentation {
    public typealias Body = DataRepresentation<Item>
    public var body: DataRepresentation<Item> { return self }
    public init(exporting: @escaping (Item) async throws -> Data, importing: @escaping (Data) async throws -> Item) {}
}

public struct FileRepresentation<Item: Transferable>: TransferRepresentation {
    public typealias Body = FileRepresentation<Item>
    public var body: FileRepresentation<Item> { return self }
    public init(exporting: @escaping (Item) async throws -> FileRepresentationSentTransferredFile, importing: @escaping (FileRepresentationReceivedTransferredFile) async throws -> Item) {}
    public init(contentType: UTType, exporting: @escaping (Item) async throws -> FileRepresentationSentTransferredFile, importing: @escaping (FileRepresentationReceivedTransferredFile) async throws -> Item) {}
}

public struct FileRepresentationSentTransferredFile: Sendable {
    public init(_ file: URL, allowAccessingOriginalFile: Bool = false) {}
}
public struct FileRepresentationReceivedTransferredFile: Sendable {
    public init(_ file: URL, isOriginalFile: Bool = false) {}
}

public struct NeverTransfer: TransferRepresentation {
    public typealias Item = Never
    public typealias Body = NeverTransfer
    public var body: NeverTransfer { return self }
    public init() {}
}
extension Never: Transferable {
    public typealias Representation = NeverTransfer
    public static var transferRepresentation: NeverTransfer { return NeverTransfer() }
}
