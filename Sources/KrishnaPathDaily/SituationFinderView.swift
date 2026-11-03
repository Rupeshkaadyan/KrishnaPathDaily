import SwiftUI

// MARK: - "What are you facing?"
//
// A wall of situations, not feelings. Each opens onto two or three real verses
// from the shipped library and one step. Scripture text is never written here:
// the verses come from `GitaLibrary`, and our own framing is labelled "Our
// reading" so nothing we wrote can be mistaken for the Gita's words.

struct SituationFinderView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var lang = LanguageManager.shared
    private var isHi: Bool { lang.current == .hindi }

    @State private var query = ""
    private var results: [Situation] { SituationFinder.matching(query) }

    private let columns = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    searchField
                    if results.isEmpty {
                        emptyState
                    } else {
                        LazyVGrid(columns: columns, spacing: 10) {
                            ForEach(results) { situation in
                                NavigationLink {
                                    SituationDetailView(situation: situation)
                                } label: {
                                    card(situation)
                                }
                                .buttonStyle(SmoothPressStyle())
                                .accessibilityIdentifier("situation-\(situation.id)")
                            }
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 40)
            }
            .background(Color.adaptiveBackground.ignoresSafeArea())
            .navigationTitle(isHi ? "क्या चल रहा है?" : "What are you facing?")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(isHi ? "बंद" : "Close") { dismiss() }
                        .foregroundColor(.adaptiveGold)
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(isHi ? "जीवन की स्थितियाँ" : "LIFE SITUATIONS")
                .font(.system(size: 11, weight: .semibold))
                .tracking(1.4)
                .foregroundColor(.adaptiveGold)
            Text(isHi ? "जो सचमुच चल रहा है" : "Start from what is actually happening")
                .font(.custom("Georgia", size: 22).bold())
                .foregroundColor(.adaptiveText)
                .fixedSize(horizontal: false, vertical: true)
            Text(isHi
                 ? "हर स्थिति में असली श्लोक और एक छोटा कदम। कोई अनुमानित उद्धरण नहीं।"
                 : "Two or three real verses and one step for each. No invented quotations.")
                .font(.system(size: 13))
                .foregroundColor(.adaptiveSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.adaptiveSecondary)
            TextField(isHi ? "जैसे: क्रोध, डर, काम" : "e.g. anger, fear, work", text: $query)
                .font(.system(size: 14))
                .foregroundColor(.adaptiveText)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 13))
                        .foregroundColor(.adaptiveSecondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.adaptiveCard))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
        .accessibilityIdentifier("situation-search")
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(isHi ? "इस शब्द से कुछ नहीं मिला।" : "Nothing matches that word yet.")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.adaptiveText)
            Text(isHi
                 ? "पूरी सूची देखने के लिए खोज हटाइए, या कृष्ण मार्गदर्शक में सीधे पूछिए।"
                 : "Clear the search for the full list, or ask the Krishna Guide directly.")
                .font(.system(size: 12))
                .foregroundColor(.adaptiveSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.adaptiveCard))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
    }

    private func card(_ situation: Situation) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: situation.icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.adaptiveGold)
            Text(isHi ? situation.titleHi : situation.titleEn)
                .font(.system(size: 13.5, weight: .semibold))
                .foregroundColor(.adaptiveText)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            Text(isHi ? situation.promptHi : situation.promptEn)
                .font(.system(size: 11.5))
                .foregroundColor(.adaptiveSecondary)
                .multilineTextAlignment(.leading)
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Text(isHi ? "\(situation.refs.count) श्लोक" : "\(situation.refs.count) verses")
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(.adaptiveGold.opacity(0.85))
        }
        .padding(13)
        .frame(maxWidth: .infinity, minHeight: 132, alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color.adaptiveCard))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
    }
}

struct SituationDetailView: View {
    let situation: Situation

    @ObservedObject private var lang = LanguageManager.shared
    @ObservedObject private var store = AppStore.shared
    private var isHi: Bool { lang.current == .hindi }
    private var verses: [GitaLibraryVerse] { SituationFinder.verses(for: situation) }
    @State private var saved = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(isHi ? situation.titleHi : situation.titleEn)
                        .font(.custom("Georgia", size: 24).bold())
                        .foregroundColor(.adaptiveText)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(isHi ? situation.promptHi : situation.promptEn)
                        .font(.system(size: 14))
                        .foregroundColor(.adaptiveSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                ourReading

                ForEach(verses, id: \.id) { verse in
                    verseCard(verse)
                }

                step
                saveButton
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 40)
        }
        .background(Color.adaptiveBackground.ignoresSafeArea())
        .navigationTitle(isHi ? "श्लोक" : "Verses")
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Ours, and labelled: the Gita's words are in the verse cards below.
    private var ourReading: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(isHi ? "हमारा पाठ" : "OUR READING")
                .font(.system(size: 9.5, weight: .semibold))
                .tracking(1.4)
                .foregroundColor(.adaptiveGold)
            Text(isHi ? situation.noteHi : situation.noteEn)
                .font(.system(size: 13))
                .foregroundColor(.adaptiveText.opacity(0.92))
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.adaptiveGold.opacity(0.07)))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.adaptiveGold.opacity(0.2), lineWidth: 1))
        .accessibilityIdentifier("situation-reading")
    }

    private func verseCard(_ verse: GitaLibraryVerse) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(verse.ref)
                .font(.system(size: 10.5, weight: .semibold))
                .tracking(1.2)
                .foregroundColor(.adaptiveGold)
            Text(verse.sanskrit)
                .font(.custom("Georgia", size: 16))
                .foregroundColor(.adaptiveText)
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)
            Text(isHi ? (verse.hindi ?? verse.english) : verse.english)
                .font(.system(size: 13))
                .foregroundColor(.adaptiveText.opacity(0.92))
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
            // The gloss, when this verse has one — never invented if it doesn't.
            WordByWordSection(verseRef: verse.ref)
        }
        .padding(15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color.adaptiveCard))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
        .accessibilityIdentifier("situation-verse-\(verse.id)")
    }

    /// Saving is local and private: the entry lands in the on-device journal,
    /// with the verses' references, not their text reworded.
    private var saveButton: some View {
        Button {
            store.addJournal(SituationFinder.journalEntry(for: situation, isHi: isHi))
            Haptics.success()
            withAnimation(.easeOut(duration: 0.2)) { saved = true }
            ToastCenter.shared.show(isHi ? "जर्नल में सहेजा गया" : "Saved to your journal")
        } label: {
            HStack(spacing: 8) {
                Image(systemName: saved ? "checkmark.circle.fill" : "book.closed")
                    .font(.system(size: 14, weight: .semibold))
                Text(saved ? (isHi ? "सहेजा गया" : "Saved to journal") : (isHi ? "जर्नल में सहेजें" : "Save to journal"))
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundColor(saved ? .adaptiveSecondary : .adaptiveGold)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.adaptiveGold.opacity(saved ? 0.05 : 0.10)))
        }
        .buttonStyle(SmoothPressStyle())
        .disabled(saved)
        .accessibilityIdentifier("situation-save")
    }

    private var step: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "arrow.right.circle.fill")
                    .font(.system(size: 14))
                    .foregroundColor(.adaptiveGold)
                Text(isHi ? "एक कदम" : "One step")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.adaptiveGold)
            }
            Text(isHi ? situation.stepHi : situation.stepEn)
                .font(.system(size: 13.5, weight: .medium))
                .foregroundColor(.adaptiveText)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color.adaptiveCard))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.adaptiveGold.opacity(0.22), lineWidth: 1))
        .accessibilityIdentifier("situation-step")
    }
}
