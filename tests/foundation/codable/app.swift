import Foundation

struct Item: Codable, Equatable {
    var name: String
    var count: Int
    var ratio: Double
    var flag: Bool
    var tags: [String]
}
struct Box: Codable, Equatable {
    var item: Item
    var opt: String?
}

@main
struct App {
    static func main() {
        let box = Box(item: Item(name: "widget", count: 3, ratio: 1.5, flag: true, tags: ["a", "b"]), opt: nil)
        let enc = JSONEncoder()
        do {
            let data = try enc.encode(box)
            let s = String(decoding: (0..<data.count).map { data.ns.bytes()![$0] }, as: UTF8.self)
            print("enc=\(s)")
            let dec = JSONDecoder()
            let back = try dec.decode(Box.self, from: data)
            print("dec=\(back == box) \(back.item.name) \(back.item.count) \(back.item.ratio) \(back.item.flag) \(back.item.tags) opt=\(back.opt == nil)")
            let pretty = JSONEncoder.OutputFormatting([.prettyPrinted, .sortedKeys])
            let enc2 = JSONEncoder()
            enc2.outputFormatting = pretty
            let d2 = try enc2.encode(Item(name: "x", count: 1, ratio: 0.5, flag: false, tags: []))
            print("pretty=\(String(decoding: (0..<d2.count).map { d2.ns.bytes()![$0] }, as: UTF8.self))")
            do {
                _ = try dec.decode(Item.self, from: Data(Array("bad".utf8)))
                print("bad=noerror")
            } catch { print("bad=error") }
        } catch { print("FAIL \(error)") }
    }
}
