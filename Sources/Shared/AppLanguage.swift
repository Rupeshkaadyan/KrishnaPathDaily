import Foundation
import SwiftUI

// MARK: - App language (English / हिन्दी), user choice persisted.
// Auto default: follows the device language on first launch.
enum AppLanguage: String, CaseIterable, Identifiable {
    case english = "English"
    case hindi = "हिन्दी"
    var id: String { rawValue }
}

@MainActor
final class LanguageManager: ObservableObject {
    static let shared = LanguageManager()

    @Published var current: AppLanguage {
        didSet { UserDefaults.standard.set(current.rawValue, forKey: "app.language") }
    }

    private init() {
        if let saved = UserDefaults.standard.string(forKey: "app.language"),
           let lang = AppLanguage(rawValue: saved) {
            current = lang
        } else if Locale.preferredLanguages.first?.hasPrefix("hi") == true {
            current = .hindi
        } else {
            current = .english
        }
    }
}

// MARK: - Localized strings (the ~40 core UI strings users see most)
enum L10n: String, CaseIterable {
    case home, meditate, journal, profile
    case goodMorning, goodAfternoon, goodEvening
    case todaysGuidance, todaysVerse, dailyVerse
    case moodCheck, learnGrow, reflections, settings
    case sounds, krishnaGuide, notifications, myProgress, wisdomJar
    case savedVerses, language, privacy, theme
    case howFeeling, chooseMood
    case beginJourney, getStarted, next, back, close, save, cancel, done
    case nowPlaying, paused, playSound, pauseSound, stopSound
    case proTitle, proOwned, restore
    case scriptureFree, upgrade
    case guidance, appearance, preferences, about
    case on, loops, version, onDevice
    case japaMala, gitaLibrary, gratitude, practice, explore, yourSpace

    func text(_ lang: AppLanguage) -> String {
        let hi: [L10n: String] = [
            .home: "होम", .meditate: "ध्यान", .journal: "जर्नल", .profile: "प्रोफ़ाइल",
            .goodMorning: "सुप्रभात ☀️", .goodAfternoon: "शुभ अपराह्न 🌤", .goodEvening: "शुभ संध्या 🌙",
            .todaysGuidance: "आज का मार्गदर्शन", .todaysVerse: "आज का श्लोक", .dailyVerse: "दैनिक श्लोक",
            .moodCheck: "मन की स्थिति", .learnGrow: "सीखें और बढ़ें", .reflections: "चिंतन", .settings: "सेटिंग्स",
            .sounds: "अंबिएंट ध्वनियाँ", .krishnaGuide: "कृष्ण गाइड", .notifications: "सूचनाएँ", .myProgress: "मेरी प्रगति",
            .wisdomJar: "विस्डम जार",
            .savedVerses: "सहेजे गए श्लोक", .language: "भाषा", .privacy: "गोपनीयता", .theme: "थीम",
            .howFeeling: "आज आप कैसा महसूस कर रहे हैं?", .chooseMood: "एक भाव चुनें, और कृष्ण को आपका मार्गदर्शन करने दें।",
            .beginJourney: "अपनी यात्रा शुरू करें", .getStarted: "शुरू करें", .next: "आगे", .back: "वापस", .close: "बंद करें", .save: "सहेजें", .cancel: "रद्द करें", .done: "पूर्ण",
            .nowPlaying: "बज रहा है", .paused: "रुका हुआ", .playSound: "ध्वनि चलाएँ", .pauseSound: "ध्वनि रोकें", .stopSound: "ध्वनि बंद करें",
            .proTitle: "कृष्ण पाथ प्रो", .proOwned: "प्रो सक्रिय है 🪷", .restore: "पुनर्स्थापित करें",
            .scriptureFree: "श्लोक हमेशा मुफ़्त", .upgrade: "प्रो अनलॉक करें",
            .guidance: "आज का मार्गदर्शन", .appearance: "रूप-रंग", .preferences: "पसंद", .about: "ऐप के बारे में",
            .on: "चालू", .loops: "लूप्स", .version: "संस्करण", .onDevice: "डिवाइस पर ही",
            .japaMala: "जप माला · जप काउंटर", .gitaLibrary: "गीता पुस्तकालय", .gratitude: "कृतज्ञता",
            .practice: "साधना", .explore: "खोजें", .yourSpace: "आप"
        ]
        let en: [L10n: String] = [
            .home: "Home", .meditate: "Meditate", .journal: "Journal", .profile: "Profile",
            .goodMorning: "Good Morning ☀️", .goodAfternoon: "Good Afternoon 🌤", .goodEvening: "Good Evening 🌙",
            .todaysGuidance: "Today's Guidance", .todaysVerse: "Today's Verse", .dailyVerse: "Daily Verse",
            .moodCheck: "Mood Check", .learnGrow: "Learn & Grow", .reflections: "Reflections", .settings: "Settings",
            .sounds: "Ambient Sounds", .krishnaGuide: "Krishna Guide", .notifications: "Notifications", .myProgress: "My Progress",
            .wisdomJar: "Wisdom Jar",
            .savedVerses: "Saved Verses", .language: "Language", .privacy: "Privacy", .theme: "Theme",
            .howFeeling: "How are you feeling today?", .chooseMood: "Choose a mood, and let Krishna guide you.",
            .beginJourney: "Begin Your Journey", .getStarted: "Get Started", .next: "Next", .back: "Back", .close: "Close", .save: "Save", .cancel: "Cancel", .done: "Done",
            .nowPlaying: "Now playing", .paused: "Paused", .playSound: "Play sound", .pauseSound: "Pause sound", .stopSound: "Stop sound",
            .proTitle: "Krishna Path Pro", .proOwned: "Pro active 🪷", .restore: "Restore",
            .scriptureFree: "Scripture always free", .upgrade: "Upgrade to Pro",
            .guidance: "Today's Guidance", .appearance: "Appearance", .preferences: "Preferences", .about: "About",
            .on: "on", .loops: "loops", .version: "Version", .onDevice: "On-device only",
            .japaMala: "Japa Mala · Prayer Counter", .gitaLibrary: "Gita Library", .gratitude: "Gratitude",
            .practice: "Practice", .explore: "Explore", .yourSpace: "You"
        ]
        return lang == .hindi ? hi[self] ?? "" : en[self] ?? ""
    }
}

/// Global convenience: `loc(.home)` in any context.
/// Main thread uses the live manager; elsewhere reads the persisted choice
/// (the widget and model layers call this without a MainActor context).
func loc(_ key: L10n) -> String {
    if Thread.isMainThread {
        let lang = MainActor.assumeIsolated { LanguageManager.shared.current }
        return key.text(lang)
    }
    let raw = UserDefaults.standard.string(forKey: "app.language")
    let lang = AppLanguage(rawValue: raw ?? "") ?? .english
    return key.text(lang)
}
