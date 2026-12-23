import SwiftUI

struct ShapeDemo: View {
    var body: some View {
        ZStack {
            Color.red
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.blue)
                .frame(width: 40, height: 20)
            Rectangle()
                .stroke(Color.green, lineWidth: 2)
                .frame(width: 30, height: 30)
            Circle()
                .fill(Color.yellow)
                .frame(width: 16, height: 16)
            Capsule().fill(Color.orange)
            Ellipse().stroke(Color.purple, lineWidth: 1)
            Path { p in
                p.move(to: CGPoint(x: 0, y: 0))
                p.addLine(to: CGPoint(x: 10, y: 10))
                p.closeSubpath()
            }
            .stroke(Color.black, lineWidth: 1)
        }
        .frame(width: 100, height: 100)
        .background(Color.white)
        .cornerRadius(4)
        .opacity(0.9)
        .shadow(radius: 2)
    }
}
