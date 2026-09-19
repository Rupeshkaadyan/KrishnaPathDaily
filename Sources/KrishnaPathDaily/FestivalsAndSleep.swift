import SwiftUI

// MARK: - Spiritual calendar + festival mode
// Recurring lunar/tithi-aware approximations use fixed reference dates;
// major solar festivals (Janmashtami shifts yearly) are dated per year 2025-2027.

struct Festival: Identifiable {
    let name: String
    let nameHi: String
    let month: Int
    let day: Int          // calendar day (approx for lunar festivals)
    let years: [Int]      // which years this fixed date applies (lunar ones drift)
    let verse: (ch: Int, v: Int)
    let symbol: String

    var id: String { name }
    static func == (a: Festival, b: Festival) -> Bool { a.id == b.id }
}

// Ekādaśī = 11th lunar day — falls twice a month; approximated as the 11th and 26th.
// Precise tithi times vary; this keeps the ritual visible without a panchang service.
struct FestivalEngine {
    static func today(_ now: Date = Date()) -> Festival? {
        let cal = Calendar.current
        let y = cal.component(.year, from: now)
        let m = cal.component(.month, from: now)
        let d = cal.component(.day, from: now)

        for f in festivals {
            if f.month == m && f.day == d && f.years.contains(y) { return f }
        }
        // Ekādaśī days (11th / 26th of every month — devotional approximation)
        if d == 11 || d == 26 {
            return Festival(name: "Ekādaśī", nameHi: "एकादशी", month: m, day: d, years: [y],
                            verse: (10, 41), symbol: "moon.stars")
        }
        return nil
    }

    static let festivals: [Festival] = [
        Festival(name: "Janmashtami", nameHi: "जन्माष्टमी", month: 8, day: 16, years: [2025],
                 verse: (4, 8), symbol: "sparkles"),
        Festival(name: "Janmashtami", nameHi: "जन्माष्टमी", month: 9, day: 4, years: [2026],
                 verse: (4, 8), symbol: "sparkles"),
        Festival(name: "Janmashtami", nameHi: "जन्माष्टमी", month: 8, day: 24, years: [2027],
                 verse: (4, 8), symbol: "sparkles"),
        Festival(name: "Diwali", nameHi: "दीपावली", month: 10, day: 20, years: [2025],
                 verse: (10, 11), symbol: "flame.fill"),
        Festival(name: "Diwali", nameHi: "दीपावली", month: 11, day: 8, years: [2026],
                 verse: (10, 11), symbol: "flame.fill"),
        Festival(name: "Diwali", nameHi: "दीपावली", month: 10, day: 29, years: [2027],
                 verse: (10, 11), symbol: "flame.fill"),
        Festival(name: "Gita Jayanti", nameHi: "गीता जयंती", month: 12, day: 1, years: [2025],
                 verse: (18, 66), symbol: "book.fill"),
        Festival(name: "Gita Jayanti", nameHi: "गीता जयंती", month: 12, day: 21, years: [2026],
                 verse: (18, 66), symbol: "book.fill"),
        Festival(name: "Gita Jayanti", nameHi: "गीता जयंती", month: 12, day: 10, years: [2027],
                 verse: (18, 66), symbol: "book.fill"),
        Festival(name: "Ram Navami", nameHi: "राम नवमी", month: 4, day: 6, years: [2025, 2026, 2027],
                 verse: (4, 7), symbol: "sun.max.fill"),
        Festival(name: "Maha Shivaratri", nameHi: "महाशिवरात्रि", month: 2, day: 26, years: [2025],
                 verse: (9, 22), symbol: "moon.fill"),
        Festival(name: "Maha Shivaratri", nameHi: "महाशिवरात्रि", month: 2, day: 15, years: [2026],
                 verse: (9, 22), symbol: "moon.fill"),
        Festival(name: "Maha Shivaratri", nameHi: "महाशिवरात्रि", month: 3, day: 6, years: [2027],
                 verse: (9, 22), symbol: "moon.fill"),
        Festival(name: "Holi", nameHi: "होली", month: 3, day: 14, years: [2025],
                 verse: (12, 15), symbol: "paintpalette.fill"),
        Festival(name: "Holi", nameHi: "होली", month: 3, day: 3, years: [2026, 2027],
                 verse: (12, 15), symbol: "paintpalette.fill"),
        Festival(name: "Guru Purnima", nameHi: "गुरु पूर्णिमा", month: 7, day: 10, years: [2025],
                 verse: (4, 34), symbol: "graduationcap.fill"),
        Festival(name: "Guru Purnima", nameHi: "गुरु पूर्णिमा", month: 7, day: 29, years: [2026],
                 verse: (4, 34), symbol: "graduationcap.fill"),
        Festival(name: "Guru Purnima", nameHi: "गुरु पूर्णिमा", month: 7, day: 18, years: [2027],
                 verse: (4, 34), symbol: "graduationcap.fill"),
    ]

    /// Next upcoming festival (for the "coming soon" hint).
    static func next(after now: Date = Date()) -> (Festival, Int)? {
        let cal = Calendar.current
        for offset in 1...366 {
            guard let d = cal.date(byAdding: .day, value: offset, to: now),
                  let f = today(d) else { continue }
            if f.name == "Ekādaśī" { continue } // Ekādaśī is frequent; show named festivals first
            return (f, offset)
        }
        return nil
    }
}

// MARK: - Festival card (Home overlay when it's the day)

struct FestivalCard: View {
    let festival: Festival
    @ObservedObject private var lang = LanguageManager.shared
    @State private var showVerse = false
    private var isHi: Bool { lang.current == .hindi }

    var body: some View {
        Button { withAnimation { showVerse = true } } label: {
            HStack(spacing: 12) {
                Image(systemName: festival.symbol)
                    .font(.system(size: 22))
                    .foregroundColor(VerseShareCard.gold)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(VerseShareCard.gold.opacity(0.16)))
                VStack(alignment: .leading, spacing: 3) {
                    Text(isHi ? festival.nameHi : festival.name)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                    Text(isHi ? "आज का विशेष श्लोक देखने के लिए टैप करें" : "Tap for today's special verse")
                        .font(.system(size: 11))
                        .foregroundColor(.white.opacity(0.7))
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white.opacity(0.6))
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(LinearGradient(colors: [VerseShareCard.gold.opacity(0.30), VerseShareCard.gold.opacity(0.10)],
                                     startPoint: .topLeading, endPoint: .bottomTrailing)))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(VerseShareCard.gold.opacity(0.45), lineWidth: 1))
        }
        .buttonStyle(SmoothPressStyle())
        .fullScreenCover(isPresented: $showVerse) {
            FestivalVerseCover(festival: festival)
        }
        .accessibilityLabel(isHi ? "आज \(festival.nameHi) है" : "Today is \(festival.name)")
    }
}

struct FestivalVerseCover: View {
    let festival: Festival
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var lang = LanguageManager.shared
    private var isHi: Bool { lang.current == .hindi }

    var body: some View {
        ZStack {
            Image("VerseBackground").resizable().scaledToFill().ignoresSafeArea()
                .overlay(Color.black.opacity(0.35).ignoresSafeArea())
            ScrollView {
                VStack(spacing: 20) {
                    HStack {
                        Button { dismiss() } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 44, height: 44)
                                .background(Circle().fill(.ultraThinMaterial))
                        }
                        .accessibilityLabel("Close")
                        Spacer()
                    }
                    .padding(.horizontal, 20)

                    Spacer(minLength: 20)

                    Image(systemName: festival.symbol)
                        .font(.system(size: 30))
                        .foregroundColor(VerseShareCard.gold)
                    Text(isHi ? festival.nameHi : festival.name)
                        .font(.custom("Georgia", size: 26).bold())
                        .foregroundColor(.white)
                    Text(isHi ? "आज का विशेष श्लोक" : "Today's special verse")
                        .font(.system(size: 11, weight: .semibold))
                        .tracking(1.5)
                        .foregroundColor(VerseShareCard.paleGold)

                    if let v = GitaLibrary.verse(chapter: festival.verse.ch, verse: festival.verse.v) {
                        Text(v.sanskrit)
                            .font(.system(size: 19))
                            .lineSpacing(8)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)

                        Text(v.english)
                            .font(.custom("Georgia", size: 15).italic())
                            .lineSpacing(5)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.white.opacity(0.9))
                            .padding(.horizontal, 28)

                        Text("— \(v.ref) —")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(VerseShareCard.paleGold)
                    }
                }
                .padding(.bottom, 40)
            }
        }
    }
}

// MARK: - Sleep mode (after 10pm — the app winds down with you)

struct SleepBannerModel {
    let title: String
    let subtitle: String
    let cta: String

    static func current(_ now: Date = Date(), isHi: Bool) -> SleepBannerModel? {
        let hour = Calendar.current.component(.hour, from: now)
        guard hour >= 22 || hour < 5 else { return nil }
        return isHi
            ? SleepBannerModel(title: "शुभ रात्रि 🌙",
                               subtitle: "दिन को कृष्ण के साथ समाप्त करो — एक शांत श्लोक के साथ",
                               cta: "रात्रि शांति शुरू करें")
            : SleepBannerModel(title: "Shubh Ratri 🌙",
                               subtitle: "End your day with Krishna — one calm verse",
                               cta: "Begin night calm")
    }
}

struct SleepRitualView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var lang = LanguageManager.shared
    @ObservedObject private var theme = ThemeManager.shared
    @ObservedObject private var audio = AudioEngine.shared
    /// True once the rain has been started from this ritual. The controls then
    /// live HERE, so pausing never means hunting for another screen.
    @State private var rainStarted = false
    private var isHi: Bool { lang.current == .hindi }

    private var rainSound: AmbientSound? { AmbientSound.all.first { $0.id == "rain" } }
    private var rainIsLoaded: Bool { audio.current?.id == "rain" }
    private var rainIsPlaying: Bool { rainIsLoaded && audio.isPlaying }

    private var nightVerse: GitaLibraryVerse {
        GitaLibrary.verse(chapter: 6, verse: 35) ?? gitaLibrary[0]
    }

    var body: some View {
        ZStack {
            Image("verse_night").resizable().scaledToFill().ignoresSafeArea()
                .overlay(Color.black.opacity(0.45).ignoresSafeArea())
            VStack(spacing: 22) {
                Spacer()
                Image("IconMoon").resizable().scaledToFit().frame(width: 42, height: 42).foregroundColor(VerseShareCard.paleGold)
                Text(isHi ? "शुभ रात्रि" : "Shubh Ratri")
                    .font(.custom("Georgia", size: 28))
                    .foregroundColor(.white)
                Text(isHi
                     ? "मन शांत करो — रात का अंतिम विचार कृष्ण हो।"
                     : "Settle the mind — let the last thought of the day be Krishna.")
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 34)

                Text(nightVerse.sanskrit)
                    .font(.system(size: 17))
                    .lineSpacing(7)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white.opacity(0.95))
                    .padding(.horizontal, 28)

                Text(nightVerse.english)
                    .font(.custom("Georgia", size: 14).italic())
                    .lineSpacing(4)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white.opacity(0.85))
                    .padding(.horizontal, 30)

                Text("— \(nightVerse.ref) —")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(VerseShareCard.paleGold)

                Spacer();                if rainStarted {
                    // Live controls: the night calm is pausable right here.
                    VStack(spacing: 10) {
                        HStack(spacing: 14) {
                            Button {
                                Haptics.tap()
                                if rainIsPlaying {
                                    audio.pause()
                                } else if rainIsLoaded {
                                    audio.resume()
                                } else if let rain = rainSound {
                                    audio.play(rain)
                                }
                            } label: {
                                Image(systemName: rainIsPlaying ? "pause.fill" : "play.fill")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                                    .frame(width: 54, height: 54)
                                    .background(Circle().fill(VerseShareCard.gold))
                                    .shadow(color: VerseShareCard.gold.opacity(0.4), radius: 10, y: 4)
                            }
                            .buttonStyle(SmoothPressStyle())
                            .accessibilityLabel(rainIsPlaying
                                ? (isHi ? "वर्षा की ध्वनि रोकें" : "Pause the rain")
                                : (isHi ? "वर्षा की ध्वनि चालू करें" : "Play the rain"))

                            Button {
                                Haptics.tap()
                                audio.stop()
                                rainStarted = false
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(width: 46, height: 46)
                                    .background(Circle().fill(Color.white.opacity(0.16)))
                            }
                            .buttonStyle(SmoothPressStyle())
                            .accessibilityLabel(isHi ? "ध्वनि बंद करें" : "Stop the sound")

                            VStack(alignment: .leading, spacing: 2) {
                                Text(isHi ? "वर्षा" : "Rain")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.white)
                                Text(rainIsPlaying
                                     ? (isHi ? "चल रही है · रोक सकते हैं" : "Playing · pause anytime")
                                     : (isHi ? "रुकी हुई है" : "Paused"))
                                    .font(.system(size: 11))
                                    .foregroundColor(.white.opacity(0.75))
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, 30)

                        Text(isHi
                             ? "यह बंद करने पर भी चलती रहेगी — किसी भी स्क्रीन पर नीचे दिखने वाले पिल से रोक सकते हैं।"
                             : "It keeps playing if you close this — pause it from the pill at the bottom of any screen.")
                            .font(.system(size: 10.5))
                            .foregroundColor(.white.opacity(0.6))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 34)
                    }
                } else {
                    Button {
                        // Night theme + rain, then hand the controls over to the user.
                        theme.mode = .dark
                        if let rain = rainSound { audio.play(rain) }
                        Haptics.success()
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.9)) {
                            rainStarted = true
                        }
                    } label: {
                        Text(isHi ? "वर्षा + रात्रि थीम चालू करें" : "Play rain + night theme")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Capsule().fill(VerseShareCard.gold))
                            .padding(.horizontal, 30)
                    }
                    .buttonStyle(SmoothPressStyle())
                }

                Button { dismiss() } label: {
                    Text(isHi ? "बंद करें" : "Not now")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.7))
                        .padding(.bottom, 20)
                }
            }
        }
        // Re-opening the ritual while the night rain is already running shows the
        // controls immediately instead of offering to start it a second time.
        .onAppear { if rainIsLoaded { rainStarted = true } }
    }
}
