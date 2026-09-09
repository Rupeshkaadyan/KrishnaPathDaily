import SwiftUI

@main
struct KrishnaPathDailyApp: App {
    @ObservedObject private var theme = ThemeManager.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(theme.mode == .system ? nil : (theme.mode == .dark ? .dark : .light))
                .animation(.easeInOut(duration: 0.35), value: theme.mode)
        }
    }
}
