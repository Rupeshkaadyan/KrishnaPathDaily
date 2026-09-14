import SwiftUI

@main
struct KrishnaPathDailyApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @ObservedObject private var theme = ThemeManager.shared
    @ObservedObject private var deepLink = DeepLink.shared
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(theme.preferredScheme)
                .animation(.easeInOut(duration: 0.35), value: theme.mode)
                .onOpenURL { url in
                    deepLink.open(url) // kpd://verse, kpd://mood?name=Sad (widget + Siri + links)
                }
                .onContinueUserActivity(NSUserActivityTypeBrowsingWeb) { _ in } // universal links placeholder
                .onChange(of: scenePhase) { phase in
                    if phase == .active {
                        SpotlightIndexer.indexDailySlice()
                    }
                }
        }
    }
}
