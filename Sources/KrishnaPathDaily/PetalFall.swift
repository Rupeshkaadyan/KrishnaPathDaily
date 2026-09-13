import SwiftUI

// MARK: - Soft petal celebration (streak milestones)
// Gold petals drift down with sway + rotation; purely decorative overlay.

struct PetalFallView: View {
    var petalCount: Int = 14
    var duration: Double = 2.6

    @State private var animate = false

    private struct Petal: Identifiable {
        let id: Int
        let x: CGFloat       // 0...1 horizontal start
        let delay: Double
        let scale: CGFloat
        let spin: Double     // degrees of rotation over the fall
        let sway: CGFloat
        let speed: Double    // fall duration for this petal
    }

    private var petals: [Petal] {
        var list: [Petal] = []
        for i in 0..<petalCount {
            let xi: Int = (i * 71) % 100
            let si: Int = (i * 37) % 50
            let wi: Int = (i * 53) % 240
            let yi: Int = (i * 13) % 26
            let d: Double = Double(i % 7) * 0.18
            let x: CGFloat = CGFloat(xi) / 100.0
            let s: CGFloat = 0.6 + CGFloat(si) / 100.0
            let spin: Double = Double(180 + wi)
            let sway: CGFloat = CGFloat(14 + yi)
            let speed: Double = duration + Double(i % 5) * 0.22
            list.append(Petal(id: i, x: x, delay: d, scale: s, spin: spin, sway: sway, speed: speed))
        }
        return list
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(petals) { petal in
                    petalView(petal, in: geo.size)
                }
            }
            .allowsHitTesting(false)
        }
        .onAppear { animate = true }
        .accessibilityHidden(true)
    }

    private func petalView(_ petal: Petal, in size: CGSize) -> some View {
        let grad = LinearGradient(colors: [BreathLotus.petalGold.opacity(0.85),
                                           BreathLotus.petalGold.opacity(0.45)],
                                  startPoint: .top, endPoint: .bottom)
        let fallAnim = Animation.easeInOut(duration: petal.speed).delay(petal.delay)
        let spinAnim = Animation.linear(duration: petal.speed).delay(petal.delay)
        let startX = size.width * petal.x - size.width / 2 - petal.sway
        let endX = size.width * petal.x - size.width / 2 + petal.sway
        let y: CGFloat = animate ? size.height + 60 : -60
        let x: CGFloat = animate ? endX : startX
        let op: Double = animate ? 0.0 : 0.9
        let spin: Double = animate ? petal.spin : 0

        return LotusPetalPath()
            .fill(grad)
            .frame(width: 16, height: 34)
            .scaleEffect(petal.scale)
            .rotationEffect(.degrees(spin))
            .offset(x: x, y: y)
            .opacity(op)
            .animation(fallAnim, value: animate)
            .animation(spinAnim, value: animate)
    }
}
