import Foundation
import CoreGraphics
import QuartzCore
import AppKit
import SwiftUI

struct DragProbe: View {
    @State var x: CGFloat = 0
    var body: some View {
        Color.red.frame(width: 40, height: 40)
            .gesture(DragGesture(minimumDistance: 5).onChanged { v in
                x = v.translation.width
            }.onEnded { _ in
                x = 100
            })
    }
}

struct HoverProbe: View {
    @State var hovered = false
    var body: some View {
        Text("Hover").onHover { h in hovered = h }
    }
}

struct LongPressProbe: View {
    @State var pressed = false
    var body: some View {
        Text("Press").onLongPressGesture { pressed = true }
    }
}

struct ContextProbe: View {
    var body: some View {
        Text("Item").contextMenu {
            Button("Copy") {}
            Button("Delete") {}
        }
    }
}

struct ToolbarProbe: View {
    var body: some View {
        Text("Body").toolbar {
            ToolbarItem(placement: "primaryAction") {
                Button("Add") {}
            }
            ToolbarItem(placement: "secondaryAction") {
                Button("Remove") {}
            }
        }
    }
}

struct SearchProbe: View {
    @State var text = "query"
    var body: some View {
        Text("List").searchable(text: $text, prompt: "Find")
    }
}

struct SafeAreaProbe: View {
    var body: some View {
        Text("Content").safeAreaInset(edge: .bottom) {
            Text("Footer").padding(4).background(Color.gray)
        }
    }
}

struct PopoverProbe: View {
    @State var show = true
    var body: some View {
        Text("Anchor").popover(isPresented: $show) {
            Text("Popover")
        }
    }
}

struct VFProbe: View {
    var body: some View {
        ViewThatFits {
            Text("Wide Label Here")
            Text("Narrow")
        }
    }
}

struct CustomLayout: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
        let w = subviews.reduce(0) { $0 + $1.size.width } + 6 * CGFloat(max(0, subviews.count - 1))
        let h = subviews.map { $0.size.height }.max() ?? 0
        return CGSize(width: proposal.width ?? w, height: proposal.height ?? h)
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
        // reverse order placement, bottom aligned
        var x = bounds.minX
        for i in 0..<subviews.count {
            let s = subviews[i].size
            subviews[i].place(at: CGPoint(x: x, y: bounds.maxY - s.height), proposal: ProposedViewSize(width: s.width, height: s.height))
            x += s.width + 6
        }
    }
}

struct LayoutProbe19: View {
    var body: some View {
        CustomLayout {
            Color.red.frame(width: 10, height: 10)
            Color.green.frame(width: 20, height: 20)
        }
        .frame(width: 100, height: 30)
    }
}

struct MenuProbe: View {
    var body: some View {
        Menu("Actions") {
            Button("One") {}
            Button("Two") {}
        }
    }
}

struct DisclosureProbe: View {
    @State var expanded = true
    var body: some View {
        DisclosureGroup("Details", isExpanded: $expanded) {
            Text("Inner")
        }
    }
}

struct OutlineProbe: View {
    struct Node: Identifiable { let id: String; let kids: [Node]? }
    var body: some View {
        OutlineGroup<[Node], String, Text, Text, OutlineSubgroupChildren>([
            Node(id: "A", kids: [Node(id: "A1", kids: nil), Node(id: "A2", kids: nil)]),
            Node(id: "B", kids: nil),
        ], children: \.kids) { n in
            Text(n.id)
        }
    }
}

struct TimelineProbe: View {
    var body: some View {
        TimelineView(PeriodicTimelineSchedule(from: Date(timeIntervalSince1970: 0), by: 1)) { date in
            Text("tick")
        }
    }
}

struct RedactProbe: View {
    var body: some View {
        VStack {
            Text("Secret").redacted(reason: 1)
            Text("Hidden").privacySensitive()
            Text("Clear").accessibilityLabel("clear-label").keyboardShortcut("c")
        }
    }
}

struct ShareProbe: View {
    var body: some View {
        ShareLink(item: "hello") { Text("Share it") }
    }
}

struct TableProbe: View {
    struct Row: Identifiable { let id: Int; let name: String }
    var body: some View {
        Table([Row(id: 1, name: "a"), Row(id: 2, name: "b")]) {
            TableColumn<Row, Never, Text, Text>("Name", value: \.name)
        }
    }
}

struct SchemeText: View {
    @Environment(\.colorScheme) var scheme
    var body: some View {
        Text("scheme=\(scheme.rawValue)")
    }
}
struct ColorSchemeProbe: View {
    var body: some View {
        SchemeText().preferredColorScheme(.dark)
    }
}

struct AsyncProbe: View {
    var body: some View {
        AsyncImage(url: URL(string: "https://example.com/x.png")) { phase in
            Text("loading")
        }
    }
}

final class CustomRep: NSViewRepresentable {
    typealias NSViewType = NSTextField
    typealias Coordinator = Void
    var label: String
    init(label: String) { self.label = label }
    func makeNSView(context: Context) -> NSTextField {
        return NSTextField.labelWithString(label)
    }
}

struct RepProbe: View {
    var body: some View {
        Text("Host").overlay(CustomRep(label: "Native"), alignment: .bottom)
    }
}

struct GestureAndModsTest: View {
    var body: some View {
        VStack {
            DragProbe()
            HoverProbe()
            LongPressProbe()
            ContextProbe()
            ToolbarProbe()
            SearchProbe()
            SafeAreaProbe()
            PopoverProbe()
        }
    }
}

@main
struct P19Test {
    static func main() {
        // gestures
        let r1 = _SwiftUIRenderer(width: 300, height: 400)
        let c1 = r1.render(GestureAndModsTest())
        print("gestures=kinds=\(r1.stats.gestureKinds.sorted().joined(separator: ",")) drags=\(r1.stats.dragEvents > 0)")
        print("menus=context=\(r1.stats.contextMenus) items=\(r1.stats.contextMenuItems.joined(separator: ",")) toolbar=\(r1.stats.toolbarItems > 0) search=\(r1.stats.searchText) safe=\(r1.stats.safeAreaInsets) popover=\(r1.stats.popovers)")

        // ViewThatFits picks the second child (narrow) since width=60
        let r2 = _SwiftUIRenderer(width: 70, height: 30)
        _ = r2.render(VFProbe())
        print("viewThatFits=texts=\(r2.stats.texts.joined(separator: ","))")
        let r2b = _SwiftUIRenderer(width: 300, height: 30)
        _ = r2b.render(VFProbe())
        print("viewThatFits2=texts=\(r2b.stats.texts.joined(separator: ","))")

        // Custom layout: children placed in order (x=0 red 10x10, x=16 green 20x20 bottom aligned)
        let r3 = _SwiftUIRenderer(width: 100, height: 30)
        let c3 = r3.render(LayoutProbe19())
        let red = c3.rasterPixel(x: 5, y: 25)   // red at bottom-left (y=20..30)
        let green = c3.rasterPixel(x: 25, y: 10) // green at y=10..30
        print("customLayout=red=\(red.r == 255 && red.g == 0) green=\(green.g == 255 && green.r == 0)")

        // Menu / DisclosureGroup / OutlineGroup / Timeline / Table / Share / Async
        let r4 = _SwiftUIRenderer(width: 200, height: 100)
        _ = r4.render(MenuProbe())
        print("menu=texts=\(r4.stats.texts.joined(separator: ","))")
        let r5 = _SwiftUIRenderer(width: 200, height: 100)
        _ = r5.render(DisclosureProbe())
        print("disclosure=texts=\(r5.stats.texts.joined(separator: ","))")
        let r6 = _SwiftUIRenderer(width: 200, height: 100)
        _ = r6.render(OutlineProbe())
        print("outline=texts=\(r6.stats.texts.joined(separator: ","))")
        let r7 = _SwiftUIRenderer(width: 100, height: 50)
        _ = r7.render(TimelineProbe())
        print("timeline=texts=\(r7.stats.texts.joined(separator: ","))")
        let r8 = _SwiftUIRenderer(width: 200, height: 100)
        _ = r8.render(TableProbe())
        print("table=texts=\(r8.stats.texts.joined(separator: ","))")
        let r9 = _SwiftUIRenderer(width: 100, height: 40)
        _ = r9.render(ShareProbe())
        print("share=texts=\(r9.stats.texts.joined(separator: ","))")
        let r10 = _SwiftUIRenderer(width: 100, height: 40)
        _ = r10.render(AsyncProbe())
        print("async=texts=\(r10.stats.texts.joined(separator: ","))")

        // redacted / privacy / accessibility / shortcut / color scheme
        let r11 = _SwiftUIRenderer(width: 200, height: 120)
        let c11 = r11.render(RedactProbe())
        let secretPx = c11.rasterPixel(x: 10, y: 8)
        print("redacted=texts=\(r11.stats.texts.joined(separator: ",")) ax=\(r11.stats.accessibilityLabels.joined(separator: ",")) shortcut=\(r11.stats.shortcuts.joined(separator: ","))")
        let r12 = _SwiftUIRenderer(width: 100, height: 30)
        _ = r12.render(ColorSchemeProbe())
        print("colorscheme=texts=\(r12.stats.texts.joined(separator: ","))")

        // NSHostingView
        let host = NSHostingView(rootView: Text("Hosted"))
        let hc = host._renderHosted(width: 100, height: 30)
        var ink = 0
        for y in 0..<30 { for x in 0..<100 { if hc.rasterPixel(x: x, y: y).a > 0 { ink += 1 } } }
        print("hosting=ink=\(ink > 10)")

        // NSViewRepresentable in SwiftUI tree
        let r13 = _SwiftUIRenderer(width: 200, height: 60)
        _ = r13.render(RepProbe())
        print("representable=texts=\(r13.stats.texts.joined(separator: ","))")

        // Typed NavigationPath + Tab + scenes compile
        var path = NavigationPath()
        path.append("detail")
        path.append(42)
        print("navpath=count=\(path.count) empty=\(path.isEmpty)")
        path.removeLast()
        print("navpath2=count=\(path.count)")
        struct AppProbe: App {
            var body: some Scene {
                WindowGroup("Main") {
                    TabView(selection: .constant("a")) {
                        Tab("First", value: "a") { Text("TabA") }
                        Tab("Second", value: "b") { Text("TabB") }
                    }
                }
            }
        }
        let scene = AppProbe().body._sceneNode
        let r14 = _SwiftUIRenderer(width: 120, height: 40)
        let w = r14.renderScene(scene)
        print("tabscene=title=\(scene.kind) win=\(w.title) texts=\(r14.stats.texts.joined(separator: ","))")
        print("P19_TEST_DONE")
    }
}
