import SwiftUI

// MARK: - Scalable type (Dynamic Type for a point-specified design)
//
// The visual language was specified in points, and `Font.system(size:)` ignores
// the reader's text-size setting completely: a 13 pt caption stays 13 pt for
// someone who needs 30 pt. `scaledFont` renders the same design size at the
// default setting — the identity does not move — and scales it with the
// reader's setting, which is the whole point of Dynamic Type.
//
// The curve is a table, not UIFontMetrics, because this file compiles into the
// watch app too and watchOS has no UIKit. It follows Apple's growth shape:
// 1.0 at .large, ~1.35 at the largest standard size, ~3.1 at AX5.
//
// Sizes of 32 pt and above are display numerals (countdowns, hero figures).
// They stay fixed deliberately: at accessibility sizes they would fill the
// screen before any content appeared. The exceptions are listed in
// Docs/ACCESSIBILITY.md and counted by Tools/check_a11y.py.

enum DynamicTypeScale {
    /// Growth multiplier for a text-size setting. Monotonic, exactly 1.0 at the
    /// default `.large`; asserted in `AccessibilityTests`.
    static func factor(for typeSize: DynamicTypeSize) -> CGFloat {
        switch typeSize {
        case .xSmall:         return 0.82
        case .small:          return 0.88
        case .medium:         return 0.94
        case .large:          return 1.00
        case .xLarge:         return 1.12
        case .xxLarge:        return 1.23
        case .xxxLarge:       return 1.35
        case .accessibility1: return 1.64
        case .accessibility2: return 1.95
        case .accessibility3: return 2.35
        case .accessibility4: return 2.76
        case .accessibility5: return 3.12
        @unknown default:     return 1.00
        }
    }

    /// True for sizes the design keeps fixed (display numerals).
    static let displayThreshold: CGFloat = 32
}

private struct ScaledFontModifier: ViewModifier {
    let size: CGFloat
    let weight: Font.Weight
    let design: Font.Design

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    func body(content: Content) -> some View {
        content.font(.system(size: size * DynamicTypeScale.factor(for: dynamicTypeSize),
                             weight: weight,
                             design: design))
    }
}

private struct ScaledCustomFontModifier: ViewModifier {
    let name: String
    let size: CGFloat
    let weight: Font.Weight
    let italic: Bool

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    func body(content: Content) -> some View {
        var font = Font.custom(name, size: size * DynamicTypeScale.factor(for: dynamicTypeSize))
            .weight(weight)
        if italic { font = font.italic() }
        return content.font(font)
    }
}

extension View {
    /// The design's point size, scaled by the reader's text-size setting.
    func scaledFont(_ size: CGFloat,
                    weight: Font.Weight = .regular,
                    design: Font.Design = .default) -> some View {
        modifier(ScaledFontModifier(size: size, weight: weight, design: design))
    }

    /// A named typeface (the design's Georgia) at its design size, scaled by
    /// the reader's text-size setting — `Font.custom(size:)` otherwise would
    /// not honour Dynamic Type at all.
    func scaledCustomFont(_ name: String,
                          _ size: CGFloat,
                          weight: Font.Weight = .regular,
                          italic: Bool = false) -> some View {
        modifier(ScaledCustomFontModifier(name: name, size: size, weight: weight,
                                         italic: italic))
    }
}
