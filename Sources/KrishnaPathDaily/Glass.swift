import SwiftUI

// MARK: - Liquid Glass surfaces
//
// The app targets iOS 26, so the system already draws glass for its own bars,
// sheets and toolbars. What is left are the surfaces the app paints itself — the
// small pills and circles that float over content. Those were built on
// `.ultraThinMaterial`, which predates Liquid Glass and reads as a flat grey
// scrim when it sits next to the real thing. That mismatch is precisely the
// "looks cheaper than the OS" impression worth removing.
//
// So they all go through one helper. Interactive glass also picks up the system's
// press response, which is what makes a floating control feel attached to the
// finger rather than merely tinted.

extension View {
    /// Capsule-shaped glass, for pills and buttons. Interactive by default.
    func glassCapsule(tint: Color? = nil, interactive: Bool = true) -> some View {
        glassSurface(in: Capsule(), tint: tint, interactive: interactive)
    }

    /// Circular glass, for icon buttons and close controls.
    func glassCircle(tint: Color? = nil, interactive: Bool = true) -> some View {
        glassSurface(in: Circle(), tint: tint, interactive: interactive)
    }

    /// Glass in any shape.
    func glassSurface<S: Shape>(in shape: S,
                                tint: Color? = nil,
                                interactive: Bool = true) -> some View {
        modifier(GlassSurface(shape: shape, tint: tint, interactive: interactive))
    }
}

private struct GlassSurface<S: Shape>: ViewModifier {
    let shape: S
    let tint: Color?
    let interactive: Bool

    func body(content: Content) -> some View {
        var glass = Glass.regular
        if let tint { glass = glass.tint(tint) }
        if interactive { glass = glass.interactive() }
        return content.glassEffect(glass, in: shape)
    }
}
