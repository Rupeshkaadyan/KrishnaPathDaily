import SwiftUI
import AppIntents

// MARK: - Deep link router (kpd:// scheme + Siri intents)
@MainActor
final class DeepLink: ObservableObject {
    static let shared = DeepLink()

    enum Route: Equatable {
        case verse          // today's verse
        case meditate       // breathing tab
        case journal        // journal tab
        case mood(String)   // verse for a feeling
        case mala           // japa mala counter
        case library        // full Gita library
        case gratitude      // gratitude jar
        case progress       // my progress
        case jar            // the Wisdom Jar ritual
        case todayStep      // today's small step (lives on Home)
        case dailyVerse     // Morning Gita AlarmKit action
        case path           // the 21-day Sadhana Path ritual
        case reset          // a short reset practice (breath + verse)
        case challenge      // today's Gita challenge (Phase D gives it a screen)
        case situation      // "what are you facing?" — curated verse paths

        static func parse(_ url: URL) -> Route? {
            guard url.scheme == "kpd" else { return nil }
            switch url.host {
            case "verse": return .verse
            case "meditate", "breathe": return .meditate
            case "journal": return .journal
            case "mala": return .mala
            case "library", "gita": return .library
            case "gratitude": return .gratitude
            case "progress": return .progress
            case "jar", "wisdom": return .jar
            case "karma", "step": return .todayStep
            case "daily-verse": return .dailyVerse
            case "path", "today": return .path
            case "reset", "sixty": return .reset
            case "challenge": return .challenge
            case "situation", "facing": return .situation
            case "mood":
                let comps = URLComponents(url: url, resolvingAgainstBaseURL: false)
                let name = comps?.queryItems?.first(where: { $0.name == "name" })?.value ?? ""
                return name.isEmpty ? nil : .mood(name)
            default: return nil
            }
        }
    }

    @Published var pendingMood: String?   // consumed by MoodPickerView
    @Published var pendingRoute: Route?   // consumed by MainShellView
    @Published var pendingHomeNav: Route? // consumed by HomeView (mala / library / gratitude)

    /// Handle a kpd:// URL (widget taps, Siri, links).
    func open(_ url: URL) {
        guard let route = Route.parse(url) else { return }
        switch route {
        case .mood(let name):
            pendingMood = name
        case .verse, .dailyVerse, .mala, .library, .gratitude, .progress, .path, .reset:
            pendingHomeNav = route
        case .todayStep:
            // Today's step already lives on Home, so there is nothing to push.
            break
        default:
            break
        }
        pendingRoute = route
    }

    /// Mood set by a Siri intent before the URL/route path.
    func consumeInitialMood() -> String? {
        defer { pendingMood = nil }
        return pendingMood
    }
}

// MARK: - App Intents (Siri + Shortcuts + Spotlight)

@available(iOS 16.0, *)
enum FeelingMood: String, AppEnum {
    case sad = "Sad"
    case angry = "Angry"
    case worried = "Worried"
    case tired = "Tired"
    case lost = "Lost"
    case peaceful = "Peaceful"
    case grateful = "Grateful"
    case focus = "Focus"
    case lonely = "Lonely"
    case hopeful = "Hopeful"
    case overwhelmed = "Overwhelmed"
    case excited = "Excited"

    static var typeDisplayRepresentation: TypeDisplayRepresentation {
        TypeDisplayRepresentation(name: "Feeling")
    }
    static var caseDisplayRepresentations: [FeelingMood: DisplayRepresentation] {
        [
            .sad: "Sad", .angry: "Angry", .worried: "Worried", .tired: "Tired",
            .lost: "Lost", .peaceful: "Peaceful", .grateful: "Grateful", .focus: "Focus",
            .lonely: "Lonely", .hopeful: "Hopeful", .overwhelmed: "Overwhelmed", .excited: "Excited"
        ]
    }
}

@available(iOS 16.0, *)
struct OpenFeelingIntent: AppIntent {
    static let title: LocalizedStringResource = "Open My Feeling"
    static let description: IntentDescription = "See today's Gita verse for how you feel right now."
    static let openAppWhenRun: Bool = true

    @Parameter(title: "Feeling") var mood: FeelingMood

    @MainActor
    func perform() async throws -> some IntentResult {
        DeepLink.shared.pendingMood = mood.rawValue
        DeepLink.shared.pendingRoute = .mood(mood.rawValue)
        return .result()
    }
}

@available(iOS 16.0, *)
struct TodaysVerseIntent: AppIntent {
    static let title: LocalizedStringResource = "Today's Verse"
    static let description: IntentDescription = "Open today's shloka from the Bhagavad Gita."
    static let openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        DeepLink.shared.pendingRoute = .verse
        return .result()
    }
}

@available(iOS 16.0, *)
struct StartBreathingIntent: AppIntent {
    static let title: LocalizedStringResource = "Start Breathing"
    static let description: IntentDescription = "Open Krishna Breathing meditation."
    static let openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        DeepLink.shared.pendingRoute = .meditate
        return .result()
    }
}

@available(iOS 16.0, *)
struct OpenWisdomJarIntent: AppIntent {
    static let title: LocalizedStringResource = "Draw a Wisdom Card"
    static let description: IntentDescription = "Open the Wisdom Jar and draw today's card."
    static let openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        DeepLink.shared.pendingRoute = .jar
        return .result()
    }
}

@available(iOS 16.0, *)
struct OpenJapaIntent: AppIntent {
    static let title: LocalizedStringResource = "Count a Bead"
    static let description: IntentDescription = "Open the Japa Mala to continue your round."
    static let openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        DeepLink.shared.pendingRoute = .mala
        return .result()
    }
}

@available(iOS 16.0, *)
struct KrishnaPathShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: OpenFeelingIntent(),
                    phrases: [
                        "I feel \(\.$mood) in \(.applicationName)",
                        "Feeling \(\.$mood) in \(.applicationName)",
                        "\(\.$mood) in \(.applicationName)",
                        // Hindi speakers ask in Hindi; Siri matches phrases
                        // across the whole vocabulary regardless of device language.
                        "मैं \(\.$mood) हूँ \(.applicationName) में",
                        "\(.applicationName) में मेरी स्थिति बताओ"
                    ],
                    shortTitle: "Open My Feeling",
                    systemImageName: "heart.fill")
        AppShortcut(intent: TodaysVerseIntent(),
                    phrases: [
                        "Today's verse in \(.applicationName)",
                        "Daily verse in \(.applicationName)",
                        "आज का श्लोक \(.applicationName) में",
                        "दैनिक श्लोक \(.applicationName) में"
                    ],
                    shortTitle: "Today's Verse",
                    systemImageName: "book.fill")
        AppShortcut(intent: StartBreathingIntent(),
                    phrases: [
                        "Start breathing in \(.applicationName)",
                        "Meditate in \(.applicationName)",
                        "श्वास शुरू करो \(.applicationName) में",
                        "ध्यान करो \(.applicationName) में"
                    ],
                    shortTitle: "Start Breathing",
                    systemImageName: "wind")
        AppShortcut(intent: OpenWisdomJarIntent(),
                    phrases: [
                        "Draw a card in \(.applicationName)",
                        "Open the wisdom jar in \(.applicationName)",
                        "ताशीया निकालो \(.applicationName) से",
                        "विस्डम जार खोलो \(.applicationName) में"
                    ],
                    shortTitle: "Draw a Wisdom Card",
                    systemImageName: "square.stack.3d.up.fill")
        AppShortcut(intent: OpenJapaIntent(),
                    phrases: [
                        "Count a bead in \(.applicationName)",
                        "Open my japa mala in \(.applicationName)",
                        "जप माला खोलो \(.applicationName) में",
                        "माला गिननी है \(.applicationName) में"
                    ],
                    shortTitle: "Count a Bead",
                    systemImageName: "circle.circle.fill")
    }
}
