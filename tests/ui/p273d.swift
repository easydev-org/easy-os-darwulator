import Foundation
import CoreGraphics
import AppKit
import SwiftUI

struct ScrollTransProbe: View {
    var body: some View {
        VStack(spacing: 0) {
            Text("st").scrollTransition(.identity, axis: .vertical) { _, _ in EmptyVisualEffect() }
            Text("st2").scrollTransition(.animated) { _, _ in EmptyVisualEffect() }
        }.frame(width: 80, height: 40)
    }
}

struct GuideProbe: View {
    var body: some View {
        VStack(alignment: .leading) {
            Text("ag").alignmentGuide(.leading) { d in d.width * 0.25 }
            Text("ag2").alignmentGuide(.top) { d in d.height * 0.5 }
        }.frame(width: 80, height: 40)
    }
}

struct TagIDProbe: View {
    var body: some View {
        VStack {
            Text("a").tag(1)
            Text("b").tag(2).id("second")
            Text("dr").draggable("payload")
            Text("dd").dropDestination(for: String.self) { _ in }
        }.frame(width: 120, height: 80)
    }
}

struct CoverProbe: View {
    var body: some View {
        Text("base")
            .fullScreenCover(isPresented: .constant(true)) { Text("covered") }
            .frame(width: 100, height: 60)
    }
}

struct EnvProbe: View {
    var body: some View {
        Text("env").transformEnvironment(\.colorScheme) { $0 = .dark }
            .frame(width: 60, height: 20)
    }
}

struct LabelProbe: View {
    var body: some View {
        VStack {
            Toggle("L", isOn: .constant(true)).labelsHidden()
            Toggle("V", isOn: .constant(true)).labelsVisibility(.visible)
        }.frame(width: 120, height: 60)
    }
}

struct MiscProbe: View {
    var body: some View {
        VStack(spacing: 0) {
            VStack { Text("mono") }.monospaced()
            VStack { Image(systemName: "star") }.imageScale(.large)
            VStack { Text("red") }.redacted(reason: 1).overlay(Text("red").unredacted())
            Text("acc").tint(.red)
            Text("cs").containerShape(RoundedRectangle(cornerRadius: 4))
            Text("oc").onChange(of: 1) { _ in }
            Text("od").onDisappear {}
        }.frame(width: 120, height: 140)
    }
}

@main
struct Main {
    static func main() {
        let r1 = _SwiftUIRenderer(width: 80, height: 40)
        _ = r1.render(ScrollTransProbe())
        print("scroll=trans=\(r1.stats.scrollTransitions) count=\(r1.stats.scrollTransitions.count)")

        let r2 = _SwiftUIRenderer(width: 80, height: 40)
        _ = r2.render(GuideProbe())
        print("guide=\(r2.stats.alignmentGuides)")

        let r3 = _SwiftUIRenderer(width: 120, height: 80)
        _ = r3.render(TagIDProbe())
        print("tagid=tags=\(r3.stats.tagValues) ids=\(r3.stats.elementIDs) drag=\(r3.stats.dragPayloads) drop=\(r3.stats.dropDestinations)")

        let r4 = _SwiftUIRenderer(width: 100, height: 60)
        _ = r4.render(CoverProbe())
        print("cover=covers=\(r4.stats.fullScreenCovers) texts=\(r4.stats.texts)")

        let r5 = _SwiftUIRenderer(width: 60, height: 20)
        _ = r5.render(EnvProbe())
        print("env=transforms=\(r5.stats.envTransforms)")

        let r6 = _SwiftUIRenderer(width: 120, height: 60)
        _ = r6.render(LabelProbe())
        print("labels=hidden=\(r6.stats.labelsHiddenCount) texts=\(r6.stats.texts)")

        let r7 = _SwiftUIRenderer(width: 120, height: 140)
        let c7 = r7.render(MiscProbe())
        let texts = r7.stats.texts
        print("misc=mono=\(r7.stats.monospacedCount) img=\(r7.stats.imageScales) acc=\(r7.stats.accentColors) cs=\(r7.stats.containerShapes) onchg=\(r7.stats.onChangeCalls) dis=\(r7.stats.disappearCount)")
        let redDraws = c7.ops.filter { $0.name == "drawTextInRect" && $0.label == "red" }.count
        print("misc=unred=\(redDraws > 0) texts=\(texts.filter { $0 == "red" }.count)")
        print("P273D_TEST_DONE")
    }
}
