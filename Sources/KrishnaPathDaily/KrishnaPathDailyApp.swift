import SwiftUI

@main
struct KrishnaPathDailyApp: App {
    @ObservedObject private var theme = ThemeManager.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(theme.preferredScheme)
                .animation(.easeInOut(duration: 0.35), value: theme.mode)
        }
    }
}
