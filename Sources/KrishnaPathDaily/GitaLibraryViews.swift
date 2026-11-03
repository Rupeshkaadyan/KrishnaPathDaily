import SwiftUI

// MARK: - Full Gita Library (701 verses, 18 chapters)
// Chapter grid -> verse list -> verse detail (save, memorize, wallpaper, share)

struct GitaLibraryView: View {
    @ObservedObject private var lang = LanguageManager.shared
    @State private var query = ""
    @State private var isSearching = false

    private var isHi: Bool { lang.current == .hindi }

    var body: some View {
        ZStack {
            Color.adaptiveBackground.ignoresSafeArea()

            if isSearching {
                searchResults
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        searchField
                            .padding(.bottom, 4)

                        Text(isHi ? "अठारह अध्याय" : "Eighteen Chapters")
                            .font(.system(size: 11, weight: .semibold))
                            .tracking(1.5)
                            .foregroundColor(.adaptiveSecondary)

                        LazyVStack(spacing: 12) {
                            ForEach(gitaChapterInfos) { ch in
                                NavigationLink { ChapterDetailView(chapter: ch) } label: {
                                    chapterCard(ch)
                                }
                                .buttonStyle(SmoothPressStyle())
                                .simultaneousGesture(TapGesture().onEnded {
                                    AppStore.shared.markChapterVisited(ch.number)
                                })
                            }
                        }
                    }
                    .padding(20)
                }
            }
        }
        .navigationTitle(isHi ? "गीता ज्ञान कोश" : "Gita Library")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.adaptiveSecondary)
            TextField(isHi ? "खोजें — श्लोक, कीवर्ड, 2.47…" : "Search — keyword, translit, 2.47…", text: $query)
                .font(.system(size: 14))
                .foregroundColor(.adaptiveText)
                .autocorrectionDisabled()
                .accessibilityLabel(isHi ? "गीता खोजें" : "Search the Gita")
            if !query.isEmpty {
                Button { query = ""; isSearching = false } label: {
                    Image(systemName: "xmark.circle.fill").foregroundColor(.adaptiveSecondary)
                }
                .accessibilityLabel(isHi ? "खोज साफ़ करें" : "Clear search")
            }
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.adaptiveCard))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
        .onChange(of: query) { _, q in
            withAnimation(.easeInOut(duration: 0.2)) { isSearching = q.trimmingCharacters(in: .whitespaces).count >= 2 }
        }
    }

    @ViewBuilder
    private var searchResults: some View {
        let results = GitaLibrary.search(query)
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text(isHi
                     ? "\(results.count) श्लोक मिले"
                     : results.isEmpty ? "No verses found" : "\(results.count) verses found")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.adaptiveSecondary)
                    .padding(.top, 6)
                ForEach(results.prefix(40)) { v in
                    NavigationLink { LibraryVerseDetail(verse: v) } label: {
                        LibraryVerseRow(verse: v, highlight: query)
                    }
                    .buttonStyle(SmoothPressStyle())
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
    }

    private func chapterCard(_ ch: GitaChapterInfo) -> some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color.adaptiveGold.opacity(0.12))
                    .frame(width: 48, height: 48)
                Text("\(ch.number)")
                    .font(.system(size: 20, weight: .semibold, design: .serif))
                    .foregroundColor(.adaptiveGold)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(isHi ? ch.nameHi : ch.nameEn)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.adaptiveText)
                Text(isHi ? ch.nameSanskrit : ch.nameHi)
                    .font(.system(size: 12))
                    .foregroundColor(.adaptiveSecondary)
                    .lineLimit(1)
                Text(isHi ? "\(ch.verseCount) श्लोक" : "\(ch.verseCount) verses")
                    .font(.system(size: 10, weight: .medium))
                    .tracking(0.8)
                    .foregroundColor(.adaptiveGold)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.adaptiveSecondary.opacity(0.6))
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color.adaptiveCard))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
    }
}

// MARK: - Chapter detail (verse list)

struct ChapterDetailView: View {
    let chapter: GitaChapterInfo
    @ObservedObject private var lang = LanguageManager.shared
    @Environment(\.colorScheme) private var scheme
    private var isHi: Bool { lang.current == .hindi }

    private var verses: [GitaLibraryVerse] { GitaLibrary.verses(chapter: chapter.number) }

    var body: some View {
        ZStack {
            Color.adaptiveBackground.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    // Chapter intro card
                    VStack(alignment: .leading, spacing: 8) {
                        Text(isHi ? "अध्याय \(chapter.number)" : "Chapter \(chapter.number)")
                            .font(.system(size: 11, weight: .semibold))
                            .tracking(1.5)
                            .foregroundColor(.adaptiveGold)
                        Text(isHi ? chapter.nameHi : chapter.nameEn)
                            .font(.custom("Georgia", size: 22).bold())
                            .foregroundColor(.adaptiveText)
                        Text(isHi ? chapter.nameSanskrit : chapter.nameHi)
                            .font(.system(size: 13))
                            .foregroundColor(.adaptiveSecondary)
                        Text(chapter.summary)
                            .font(.custom("Georgia", size: 13).italic())
                            .lineSpacing(4)
                            .foregroundColor(.adaptiveText.opacity(0.8))
                            .padding(.top, 4)
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(LinearGradient(colors: [Color.adaptiveGold.opacity(0.10), Color.adaptiveCard],
                                                 startPoint: .top, endPoint: .bottom))
                    )
                    .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.adaptiveGold.opacity(0.22), lineWidth: 1))

                    ForEach(verses) { v in
                        NavigationLink { LibraryVerseDetail(verse: v) } label: {
                            LibraryVerseRow(verse: v)
                        }
                        .buttonStyle(SmoothPressStyle())
                    }
                }
                .padding(20)
            }
        }
        .navigationTitle(isHi ? chapter.nameHi : chapter.nameEn)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Verse row (list + search)

struct LibraryVerseRow: View {
    let verse: GitaLibraryVerse
    var highlight: String = ""
    @ObservedObject private var lang = LanguageManager.shared
    private var isHi: Bool { lang.current == .hindi }

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 6) {
                Text(verse.ref.replacingOccurrences(of: "Chapter ", with: "Ch. "))
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.adaptiveGold)
                Image("IconLotus").resizable().scaledToFit().frame(width: 10, height: 9).foregroundColor(.adaptiveGold.opacity(0.6))
            }
            Text(verse.english)
                .font(.custom("Georgia", size: 13))
                .lineSpacing(3)
                .lineLimit(2)
                .foregroundColor(.adaptiveText)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.adaptiveCard))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
    }
}

// MARK: - Verse detail (library) — save, memorize, wallpaper

struct LibraryVerseDetail: View {
    let verse: GitaLibraryVerse
    @ObservedObject private var store = AppStore.shared
    @ObservedObject private var lang = LanguageManager.shared
    @State private var showShare = false
    @State private var showWallpaper = false
    @State private var memorizing = false
    @State private var hiddenWords = 0
    @ScaledMetric(relativeTo: .body) private var sanskritSize: CGFloat = 18

    private var isHi: Bool { lang.current == .hindi }

    /// Sanskrit split into words for memorization hiding.
    private var sanskritWords: [String] { verse.sanskrit.components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty } }
    private var memorizeProgress: Double {
        guard !sanskritWords.isEmpty else { return 0 }
        return Double(hiddenWords) / Double(sanskritWords.count)
    }

    var body: some View {
        ZStack {
            Color.adaptiveBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 18) {
                    Text(isHi ? "भगवद् गीता" : "BHAGAVAD GITA")
                        .font(.system(size: 10, weight: .semibold))
                        .tracking(2.2)
                        .foregroundColor(.adaptiveGold)
                    Text(verse.ref)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.adaptiveSecondary)

                    // Sanskrit (tap to hide words in memorize mode)
                    Text(sanskritDisplay)
                        .font(.system(size: sanskritSize * store.profile.effectiveTextScale, weight: .regular))
                        .multilineTextAlignment(.center)
                        .lineSpacing(8)
                        .foregroundColor(sanskritDisplay.isEmpty ? .adaptiveGold : .adaptiveText)
                        .frame(minHeight: sanskritDisplay.isEmpty ? 60 : nil)
                        .padding(.horizontal, 6)
                        .onTapGesture { handleMemorizeTap() }

                    if memorizing {
                        memorizeBar
                    }

                    Image("IconLotus")
                        .resizable().scaledToFit()
                        .frame(width: 16, height: 15)
                        .foregroundColor(.adaptiveGold.opacity(0.85))

                    Text(verse.english)
                        .font(.custom("Georgia", size: 14 * store.profile.effectiveTextScale, relativeTo: .body).italic())
                        .lineSpacing(4)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.adaptiveSecondary)
                        .padding(.horizontal, 4)

                    // Hindi sits under the English rather than replacing it.
                    if let hi = verse.hindi {
                        Text(hi)
                            .font(.system(size: 14 * store.profile.effectiveTextScale))
                            .lineSpacing(5)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.adaptiveText)
                            .padding(.horizontal, 4)
                    }

                    WordByWordSection(verseRef: verse.ref)
                        .padding(.top, 4)

                    actionRow
                }
                .padding(22)
            }
        }
        .navigationTitle(verse.ref)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    store.toggleSaved(verse.ref, text: verse.english)
                    Haptics.tap()
                } label: {
                    Image(systemName: store.isSaved(verse.ref) ? "bookmark.fill" : "bookmark")
                        .foregroundColor(.adaptiveGold)
                }
                .accessibilityLabel(store.isSaved(verse.ref) ? "Remove bookmark" : "Save verse")
            }
        }
        .sheet(isPresented: $showShare) {
            VerseShareSheet(sanskrit: verse.sanskrit,
                            hindi: hindiOrTransliteration,
                            english: verse.english, ref: verse.ref)
        }
        .sheet(isPresented: $showWallpaper) {
            WallpaperMakerSheet(sanskrit: verse.sanskrit, english: verse.english, ref: verse.ref)
        }
    }

    /// The share card's middle line: our own Hindi meaning where the app has one,
    /// and the transliteration where it does not. Previously this was *always* the
    /// transliteration, which put a Latin-script phonetic line under a "हिन्दी"
    /// heading — not Hindi at all.
    private var hindiOrTransliteration: String { verse.hindi ?? verse.transliteration }

    private var sanskritDisplay: String {
        guard memorizing, hiddenWords > 0 else { return verse.sanskrit }
        let words = sanskritWords
        var out: [String] = []
        for (i, w) in words.enumerated() {
            out.append(i < hiddenWords ? String(repeating: "·", count: max(3, min(8, w.count))) : w)
        }
        return out.joined(separator: " ")
    }

    private var memorizeBar: some View {
        VStack(spacing: 6) {
            ProgressView(value: memorizeProgress)
                .tint(.adaptiveGold)
            Text(isHi
                 ? (memorizeProgress >= 1.0 ? "याद हो गया! 🪷" : "छुपे शब्द: \(hiddenWords)/\(sanskritWords.count) — याद करके टैप करें")
                 : (memorizeProgress >= 1.0 ? "Memorized! 🪷" : "Hidden \(hiddenWords)/\(sanskritWords.count) — recite from memory, then tap"))
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.adaptiveSecondary)
        }
        .padding(.horizontal, 20)
    }

    private func handleMemorizeTap() {
        if !memorizing {
            memorizing = true
            hiddenWords = 0
            Haptics.tap()
        } else if hiddenWords < sanskritWords.count {
            hiddenWords += 1
            Haptics.tap()
        } else {
            // Done — reset for another pass
            withAnimation { memorizing = false; hiddenWords = 0 }
        }
    }

    private var actionRow: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                actionButton(icon: memorizing ? "arrow.counterclockwise" : "brain.head.profile",
                             label: isHi ? "याद करें" : "Memorize") { handleMemorizeTap() }
                actionButton(icon: "square.and.arrow.up",
                             label: isHi ? "शेयर" : "Share") { showShare = true }
                actionButton(icon: "photo.on.rectangle.angled",
                             label: isHi ? "वॉलपेपर" : "Wallpaper") { showWallpaper = true }
            }
            Text(isHi ? "संस्कृत पर टैप करके भी याद करना शुरू करें" : "Tap the Sanskrit to start memorizing too")
                .font(.system(size: 10))
                .foregroundColor(.adaptiveSecondary.opacity(0.7))
        }
        .padding(.top, 6)
    }

    private func actionButton(icon: String, label: String, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(.adaptiveGold)
                Text(label)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.adaptiveSecondary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 64)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.adaptiveCard))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
        }
        .buttonStyle(SmoothPressStyle())
        .accessibilityLabel(label)
    }
}
