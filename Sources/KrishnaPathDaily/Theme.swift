import SwiftUI

// MARK: - Theme Mode
// Auto  = follow the system (app + icon + UI always agree)
// Day   = force light
// Night = force dark
enum ThemeMode: String, CaseIterable, Identifiable {
    case system = "Auto"
    case light = "Day"
    case dark = "Night"
    var id: String { rawValue }
}

// MARK: - Theme Manager
@MainActor
final class ThemeManager: ObservableObject {
    static let shared = ThemeManager()

    @Published var mode: ThemeMode {
        didSet { UserDefaults.standard.set(mode.rawValue, forKey: "themeMode") }
    }

    init() {
        let saved = UserDefaults.standard.string(forKey: "themeMode")
        // Migration: old builds pinned Day/Night forever once toggled.
        // Fresh default = Auto so the system theme drives everything again.
        mode = (saved == "Day") ? .light : (saved == "Night") ? .dark : .system
    }

    /// nil = follow system (Auto). Otherwise pin the scheme.
    var preferredScheme: ColorScheme? {
        switch mode {
        case .system: return nil
        case .light:  return .light
        case .dark:   return .dark
        }
    }

    /// Sun/moon button: Auto → force the opposite of the current look,
    /// Day ↔ Night, Night → back to Auto (resume following the system).
    func cycleMode(currentLookIsDark: Bool) {
        switch mode {
        case .system: mode = currentLookIsDark ? .light : .dark
        case .light:  mode = .dark
        case .dark:   mode = .system
        }
    }

    /// Icon reflecting the *current effective* look.
    func toggleIconName(currentLookIsDark: Bool) -> String {
        switch mode {
        case .system: return currentLookIsDark ? "sun.max.fill" : "moon.fill"
        case .light:  return "moon.fill"
        case .dark:   return "sun.max.fill"
        }
    }
}

// MARK: - Adaptive palette (dynamic UIColor — resolves automatically in
// Auto AND pinned modes, and updates live when the system theme changes)
extension Color {
    static func theme(_ light: Color, _ dark: Color) -> Color {
        Color(UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
    }

    // Core adaptive surfaces.
    // Day mode is deliberately WARM (deep cream, never stark white) —
    // cards and fields are tinted so gold text and soft shadows still read.
    static let adaptiveBackground = Color.theme(Color(red: 0.949, green: 0.925, blue: 0.867),   // #F2ECDD deep cream
                                               Color(red: 16/255, green: 18/255, blue: 24/255))
    static let adaptiveCard       = Color.theme(Color(red: 0.980, green: 0.957, blue: 0.902),   // warm parchment
                                               Color(red: 30/255, green: 32/255, blue: 40/255))
    static let adaptiveText       = Color.theme(.warmCharcoal, Color(red: 235/255, green: 229/255, blue: 215/255))
    static let adaptiveSecondary  = Color.theme(Color(red: 0.42, green: 0.38, blue: 0.33),      // deeper taupe for legibility
                                               Color(red: 168/255, green: 160/255, blue: 148/255))
    static let adaptiveGold       = Color.theme(Color(red: 0.62, green: 0.45, blue: 0.16),      // deep harvest gold (AA on cream)
                                               Color(red: 224/255, green: 184/255, blue: 110/255))
    // Tinted hairline for cards in light mode (barely-there, never grey-white)
    static let adaptiveHairline   = Color.theme(Color(red: 0.82, green: 0.76, blue: 0.62).opacity(0.55),
                                                Color.white.opacity(0.10))
}
