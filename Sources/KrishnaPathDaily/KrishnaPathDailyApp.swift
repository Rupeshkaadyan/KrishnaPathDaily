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
                .onChange(of: scenePhase) { _, phase in
                    if phase == .active {
                        SpotlightIndexer.refreshIfNeeded()
                    } else {
                        // Leaving the foreground is a durability moment: whatever the
                        // user typed into the journal is written before we go quiet.
                        AppStore.shared.flushJournal()
                    }
                }
                .task {
                    // Index once on first launch too — off the first frame.
                    SpotlightIndexer.refreshIfNeeded()
                }
        }
    }
}
