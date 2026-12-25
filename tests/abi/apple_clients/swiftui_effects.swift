// P27.3z+23: Apple-SDK client for effect/container/transform/text modifier
// combinations: containerBackground, contentMargins, scenePadding, colorScheme,
// textScale, strikethrough, foregroundStyle (multi), transformEffect,
// projectionEffect, rotation3DEffect, visualEffect, help, symbolEffect,
// edgesIgnoringSafeArea, safeAreaPadding, containerRelativeFrame, zIndex,
// overlay/background alignment, drawingGroup/compositingGroup.
import SwiftUI
import CoreGraphics

struct EffectsSurfaceProbe: View {
    @State private var flag = true
    private let transform = CGAffineTransform(a: 1, b: 0, c: 0, d: 1, tx: 10, ty: 0)
    private let projection = ProjectionTransform(CGAffineTransform(a: 1, b: 0, c: 0, d: 1, tx: 0, ty: 10))

    var body: some View {
        VStack(spacing: 2) {
            Text("A")
                .textScale(.default, isEnabled: true)
                .foregroundStyle(.red, .blue)
                .strikethrough(true, color: .red)
                .help("hint")
            Text("B").textScale(.secondary)
            Text("C").foregroundStyle(.primary, .secondary, .tertiary)
            Color.red.frame(width: 10, height: 10)
                .containerBackground(Color.green, for: .window)
                .containerBackground(for: .window) { Color.blue }
                .contentMargins(4, for: .scrollContent)
                .contentMargins(.horizontal, EdgeInsets(top: 2, leading: 2, bottom: 2, trailing: 2), for: .scrollIndicators)
                .scenePadding(.minimum)
                .scenePadding(.minimum, edges: .horizontal)
            Color.red.frame(width: 10, height: 10)
                .transformEffect(transform)
                .projectionEffect(projection)
            Color.blue.frame(width: 10, height: 10)
                .rotation3DEffect(.degrees(30), axis: (x: 0, y: 0, z: 1), anchor: .center, anchorZ: 0, perspective: 1)
                .rotation3DEffect(.degrees(20), axis: (x: 0, y: 1, z: 0))
            Text("VE")
                .visualEffect { content, size in _ = size; return content }
                .colorScheme(.dark)
                .edgesIgnoringSafeArea(.all)
                .ignoresSafeArea(.container, edges: .bottom)
                .safeAreaPadding(8)
                .safeAreaPadding(.horizontal, 4)
                .containerRelativeFrame([.horizontal, .vertical])
                .containerRelativeFrame(.horizontal, count: 2, spacing: 4)
                .symbolEffect(.bounce)
                .symbolEffect(.pulse, isActive: true)
                .symbolEffect(.variableColor)
                .symbolEffectsRemoved(false)
                .drawingGroup(opaque: false, colorMode: .linear)
                .compositingGroup()
                .zIndex(1)
            Color.red.frame(width: 20, height: 20)
                .overlay(alignment: .topLeading) { Color.blue.frame(width: 5, height: 5) }
                .background(alignment: .bottomTrailing) { Color.green.frame(width: 5, height: 5) }
                .aspectRatio(2.0, contentMode: .fit)
                .scaledToFit()
                .opacity(0.8)
                .blur(radius: 2)
                .mask(Rectangle())
        }
        .frame(width: 80, height: 120)
    }
}

struct EffectsNested: View {
    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.red.frame(width: 20, height: 20).zIndex(2)
            Color.blue.frame(width: 20, height: 20).zIndex(0)
            Color.green.frame(width: 10, height: 10).zIndex(1)
        }
    }
}
