import SwiftUI
import UIKit
import CoreSpotlight
import UniformTypeIdentifiers

// MARK: - Home-screen quick actions (long-press the app icon)
// Routed into the same kpd:// deep-link pipeline the widgets and Siri use.

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        // Start the cold-launch clock as early as the app is allowed to run, so
        // "first frame" is measured from the app's own start rather than guessed.
        PerfProbe.mark("launch.start")
        return true
    }

    func application(_ application: UIApplication,
                     continue userActivity: NSUserActivity,
                     restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {
        // Spotlight tap -> open today's verse
        if userActivity.activityType == CSSearchableItemActionType {
            DeepLink.shared.open(URL(string: "kpd://verse")!)
            return true
        }
        return false
    }
}

// MARK: - Spotlight indexing (verses findable from iPhone home search)

enum SpotlightIndexer {
    static let domain = "com.krishnapathensemble.krishnapathdaily.verses"
    private static let dayKey = "kpd.spotlight.indexedDay"

    /// Re-index only when the day actually changed, and never while the first
    /// frame is being drawn — this used to rebuild 30 items on EVERY activation.
    static func refreshIfNeeded() {
        let today = ISO8601DateFormatter().string(from: Calendar.current.startOfDay(for: Date()))
        guard UserDefaults.standard.string(forKey: dayKey) != today else { return }
        UserDefaults.standard.set(today, forKey: dayKey)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            DispatchQueue.global(qos: .utility).async { indexDailySlice() }
        }
    }

    /// Index a rotating daily slice of the library (Spotlight caps at ~thousands of items;
    /// 30 keeps it fresh without cost). Safe to call from any queue.
    nonisolated static func indexDailySlice() {
        let items: [CSSearchableItem] = stride(from: 0, to: min(30, gitaLibrary.count), by: 1).map { i in
            let v = gitaLibrary[(Calendar.current.ordinality(of: .day, in: .year, for: Date())! * 7 + i) % gitaLibrary.count]
            let attrs = CSSearchableItemAttributeSet(contentType: UTType.text)
            attrs.title = "Gita \(v.chapter).\(v.verse)"
            attrs.contentDescription = v.english
            attrs.keywords = ["Bhagavad Gita", "Krishna", "verse", "shloka", "chapter \(v.chapter)"]
            return CSSearchableItem(uniqueIdentifier: "gita-\(v.chapter)-\(v.verse)",
                                    domainIdentifier: domain,
                                    attributeSet: attrs)
        }
        CSSearchableIndex.default().indexSearchableItems(items) { _ in }
    }
}

// MARK: - App delegate adaptor

extension KrishnaPathDailyApp {
    // Static hooks so the shortcut taps route like deep links.
    static func handleShortcut(_ type: String) {
        switch type {
        case "com.krishnapathensemble.krishnapathdaily.verse":
            DeepLink.shared.open(URL(string: "kpd://verse")!)
        case "com.krishnapathensemble.krishnapathdaily.mood":
            DeepLink.shared.open(URL(string: "kpd://mood?name=Peaceful")!)
        case "com.krishnapathensemble.krishnapathdaily.breathe":
            DeepLink.shared.open(URL(string: "kpd://meditate")!)
        default: break
        }
    }
}
