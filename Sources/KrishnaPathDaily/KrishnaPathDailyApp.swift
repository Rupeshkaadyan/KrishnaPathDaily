import SwiftUI

@main
struct KrishnaPathDailyApp: App {
    @ObservedObject private var theme = ThemeManager.shared
    @ObservedObject private var deepLink = DeepLink.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(theme.preferredScheme)
                .animation(.easeInOut(duration: 0.35), value: theme.mode)
                .onOpenURL { url in
                    deepLink.open(url) // kpd://verse, kpd://mood?name=Sad (widget + Siri + links)
                }
        }
    }
}
