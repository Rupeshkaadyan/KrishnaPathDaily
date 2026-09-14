import SwiftUI
import UIKit
import CoreSpotlight
import UniformTypeIdentifiers

// MARK: - Home-screen quick actions (long-press the app icon)
// Routed into the same kpd:// deep-link pipeline the widgets and Siri use.

final class AppDelegate: NSObject, UIApplicationDelegate {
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

    /// Index a rotating daily slice of the library (Spotlight caps at ~thousands of items;
    /// 30 keeps it fresh without cost).
    static func indexDailySlice() {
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
