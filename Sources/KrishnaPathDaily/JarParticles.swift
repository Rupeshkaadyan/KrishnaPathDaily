import SwiftUI

// MARK: - Butterflies
// Drawn entirely in code — no assets, no licence questions. One TimelineView +
// Canvas animates every butterfly in a single layer, so a dozen glowing wings
// cost one offscreen pass, not twelve SwiftUI views.
//
// Every butterfly's position is ANALYTIC — computed from birth time, not
// integrated frame-to-frame. That makes rendering a pure function of `now`,
// which is the only pattern that works inside a Canvas (the closure cannot
// mutate state) and keeps motion deterministic.

/// One emission: where the butterflies rise from (relative 0…1 of the canvas),
/// and the colour they carry (the drawn card's accent — the light belongs to
/// the card).
struct ButterflyBurst: Equatable {
    let id: Int
    var point: CGPoint
    var tint: UIColor
    var count: Int = 12
}

struct Butterfly {
    var origin: CGPoint          // jar mouth
    var seed: Double             // per-butterfly wander/flap offset
    var spread: Double           // horizontal throw at liftoff
    var rise: Double             // total climb
    var flapSpeed: Double
    var size: CGFloat
    var born: TimeInterval       // staggered liftoff
    var life: TimeInterval
    var tint: UIColor
}

/// The swarm. Feed it bursts; it animates itself. Disabled under Reduce Motion
/// (the Jar never emits when it is on).
struct ButterflySwarm: View {
    var burst: ButterflyBurst?
    /// Ambient mode: a few dim residents circling while the jar waits —
    /// the scene is alive before the ritual starts, not only after a tap.
    var ambient: Bool = false

    @State private var butterflies: [Butterfly] = []

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            Canvas { context, size in
                let now = timeline.date.timeIntervalSinceReferenceDate
                for butterfly in butterflies {
                    draw(butterfly, now: now, in: context, size: size)
                }
            }
        }
        .allowsHitTesting(false)
        .onChange(of: burst) { _, event in
            guard let event else { return }
            emit(event)
        }
        .onAppear {
            guard ambient, butterflies.isEmpty else { return }
            // Three dim residents drifting around the jar's neighbourhood.
            for i in 0..<3 {
                butterflies.append(Butterfly(
                    origin: CGPoint(x: 0.5, y: 0.42),   // relative — resolved per frame
                    // (Butterfly is not Identifiable: it is drawn directly, never
                    // used in a ForEach.)
                    seed: Double(i) * 2.31,
                    spread: 0,
                    rise: 0,
                    flapSpeed: 5 + Double(i),
                    size: 6.5 + CGFloat(i) * 1.8,
                    born: 0,
                    life: .infinity,                     // ambient residents never age
                    tint: UIColor(red: 0.98, green: 0.86, blue: 0.55, alpha: 1)))
            }
        }
    }

    private func emit(_ event: ButterflyBurst) {
        let now = Date().timeIntervalSinceReferenceDate
        for i in 0..<event.count {
            butterflies.append(Butterfly(
                origin: CGPoint(x: event.point.x, y: event.point.y),
                seed: Double.random(in: 0 ... 6.28),
                spread: Double.random(in: -46 ... 46),
                rise: Double.random(in: 95 ... 175),
                flapSpeed: Double.random(in: 9 ... 15),
                size: CGFloat.random(in: 5.5 ... 11),
                born: now + Double(i) * 0.05,            // staggered liftoff
                life: Double.random(in: 3.6 ... 4.8),
                tint: event.tint))
        }
        if butterflies.count > 60 { butterflies.removeFirst(butterflies.count - 60) }
    }

    private func draw(_ b: Butterfly, now: TimeInterval, in context: GraphicsContext, size: CGSize) {
        let ambientResident = !b.life.isFinite
        let age = now - b.born

        // Position — analytic in `age`, in points (ambient uses relative space).
        let center: CGPoint
        let alpha: Double
        let flap: Double

        if ambientResident {
            center = CGPoint(
                x: b.origin.x * size.width + cos(now * 0.32 + b.seed) * size.width * 0.21,
                y: b.origin.y * size.height + sin(now * 0.47 + b.seed * 1.7) * size.height * 0.075)
            alpha = 0.20 + 0.10 * sin(now * 0.9 + b.seed)
            flap = abs(sin(now * b.flapSpeed + b.seed))
        } else {
            guard age >= 0 else { return }
            let t = min(age / b.life, 1)
            guard t < 1 else { return }

            // Damped throw sideways + decaying climb + gentle wander.
            // (origin is relative 0…1 — resolved against the canvas here.)
            let damping = (1 - exp(-0.9 * age)) / 0.9
            let x = b.origin.x * size.width + b.spread * damping + sin(age * 1.5 + b.seed) * 13
            let climb = b.rise * (1 - exp(-1.15 * age))
            let bob = sin(age * 1.05 + b.seed * 1.3) * 6
            let y = b.origin.y * size.height - climb + bob

            center = CGPoint(x: x, y: y)
            let fadeIn = min(age / 0.22, 1)
            let fadeOut = min((1 - t) / 0.35, 1)
            alpha = fadeIn * fadeOut
            flap = abs(sin(age * b.flapSpeed + b.seed))
        }

        guard alpha > 0.01 else { return }

        let w = b.size
        let h = b.size * (0.32 + 0.68 * flap)   // wings squash as they beat

        // Glow — a soft halo behind the body, additive so it reads as light.
        var glow = context
        glow.blendMode = .plusLighter
        let glowRect = CGRect(x: center.x - w * 2.4, y: center.y - w * 2.4,
                              width: w * 4.8, height: w * 4.8)
        let glowTint = Color(b.tint)
        glow.fill(Path(ellipseIn: glowRect),
                  with: .radialGradient(Gradient(colors: [glowTint.opacity(0.34 * alpha),
                                                          glowTint.opacity(0)]),
                                        center: center, startRadius: 1, endRadius: w * 2.4))

        // Four wings — hinged at the body, the beat driven by `flap`.
        let wingColor = Color(b.tint).opacity(0.82 * alpha)
        let shineColor = Color.white.opacity(0.5 * alpha)
        for side in [CGFloat(-1), CGFloat(1)] {
            var wing = context
            wing.translateBy(x: center.x, y: center.y)
            wing.rotate(by: .degrees(side * Double(12 + flap * 38)))

            // Upper wing: large, swept up.
            let upper = CGRect(x: side < 0 ? -w * 1.05 : w * 0.1,
                               y: -h * 1.15, width: w * 0.95, height: h * 1.15)
            wing.fill(Path(ellipseIn: upper), with: .color(wingColor))
            let shineUp = CGRect(x: upper.minX + upper.width * 0.28,
                                 y: upper.minY + upper.height * 0.3,
                                 width: upper.width * 0.42, height: upper.height * 0.4)
            wing.fill(Path(ellipseIn: shineUp), with: .color(shineColor))

            // Lower wing: smaller, tucked beneath.
            let lower = CGRect(x: side < 0 ? -w * 0.85 : w * 0.1,
                               y: h * 0.05, width: w * 0.75, height: h * 0.8)
            wing.fill(Path(ellipseIn: lower), with: .color(wingColor.opacity(0.8)))
        }

        // Body — a slim dark ellipse between the wings.
        context.fill(Path(ellipseIn: CGRect(x: center.x - w * 0.09, y: center.y - w * 0.6,
                                            width: w * 0.18, height: w * 1.2)),
                     with: .color(Color(white: 0.15).opacity(0.7 * alpha)))
    }
}

// MARK: - Depth motes
// Dust with parallax: layers drawn at different rates against the hand —
// the layer that moves MORE reads as being in front of the deck.

struct DepthMotes: View {
    var count: Int
    var drag: CGSize
    /// 1.0 = moves with the drag at deck depth. >1 floats in front, <1 behind.
    var depth: CGFloat
    var opacity: Double

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 12.0)) { timeline in
            Canvas { context, size in
                let t = timeline.date.timeIntervalSinceReferenceDate
                for i in 0..<count {
                    // Deterministic per-index seeding — no state, restart-safe.
                    let sx = fractionalSin(Double(i) * 12.9898)
                    let sy = fractionalSin(Double(i) * 78.233)
                    let speed = 0.008 + fractionalSin(Double(i) * 3.7) * 0.012
                    let x = sx * size.width + drag.width * depth
                        + sin(t * 0.14 + Double(i) * 1.7) * 6
                    let rawY = sy * size.height + t * speed * size.height + drag.height * depth * 0.5
                    let y = rawY.truncatingRemainder(dividingBy: size.height + 30) - 15
                    let d = 1.6 + fractionalSin(Double(i) * 5.3) * 1.4
                    context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: d, height: d)),
                                 with: .color(Color(white: 1, opacity: opacity)))
                }
            }
        }
        .allowsHitTesting(false)
    }

    private func fractionalSin(_ x: Double) -> Double {
        sin(x) * 43758.5453 - floor(sin(x) * 43758.5453)
    }
}
