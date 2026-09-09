import SwiftUI
import Combine

// MARK: - Theme Mode (user choice: follow system, always day, or always night)
enum ThemeMode: String, CaseIterable, Identifiable {
    case system = "Auto"
    case light = "Day"
    case dark = "Night"
    var id: String { rawValue }
}

// MARK: - Theme Manager (persists user's choice)
@MainActor
final class ThemeManager: ObservableObject {
    static let shared = ThemeManager()

    @Published var mode: ThemeMode {
        didSet { UserDefaults.standard.set(mode.rawValue, forKey: "themeMode") }
    }

    /// The ColorScheme the app should present right now (nil = follow system)
    @Published private(set) var resolvedScheme: ColorScheme?

    private var cancellable: AnyCancellable?

    private init() {
        let saved = UserDefaults.standard.string(forKey: "themeMode")
        mode = saved.flatMap(ThemeMode.init(rawValue:)) ?? .system

        // Track the system scheme so Auto mode reflects it live
        if let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first,
           let window = scene.windows.first {
            resolvedScheme = window.traitCollection.userInterfaceStyle == .dark ? .dark : .light
        } else {
            resolvedScheme = .light
        }

        cancellable = $mode.sink { [weak self] newMode in
            guard let self else { return }
            switch newMode {
            case .system:
                if let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first,
                   let window = scene.windows.first {
                    self.resolvedScheme = window.traitCollection.userInterfaceStyle == .dark ? .dark : .light
                }
            case .light: self.resolvedScheme = .light
            case .dark: self.resolvedScheme = .dark
            }
        }
    }

    func toggle() {
        mode = (resolvedScheme == .dark) ? .light : .dark
    }
}

// MARK: - Adaptive palette (day / night values side by side)
extension Color {
    /// Resolves a day/night pair against the current scheme
    static func theme(_ light: Color, _ dark: Color) -> Color {
        Color(UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
    }

    // Core adaptive surfaces
    static let adaptiveBackground = Color.theme(.warmCream, Color(red: 16/255, green: 18/255, blue: 24/255))
    static let adaptiveCard      = Color.theme(.cardCream, Color(red: 30/255, green: 32/255, blue: 40/255))
    static let adaptiveText      = Color.theme(.warmCharcoal, Color(red: 235/255, green: 229/255, blue: 215/255))
    static let adaptiveSecondary = Color.theme(.mutedTaupe, Color(red: 168/255, green: 160/255, blue: 148/255))
    static let adaptiveGold      = Color.theme(.accentGold, Color(red: 224/255, green: 184/255, blue: 110/255))
}
