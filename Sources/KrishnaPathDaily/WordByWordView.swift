import SwiftUI

// MARK: - Word by word
//
// The free layer: every glossed verse can be read word by word — Devanagari,
// IAST, and a plain-English meaning for each word. Scripture and basic word
// meanings never sit behind the paywall.
//
// The Pro layer is *study mode*, built from the same data: meanings hide so the
// reader can recall each word before tapping to check. Nothing new is invented
// for Pro — the paid layer is a way of practising the free content, not extra
// content that could drift from the shloka.
//
// A verse with no gloss in the bundled dataset shows an honest empty state. A
// meaning is never filled in to avoid a gap.

struct WordByWordSection: View {
    /// The app's display reference, e.g. "Chapter 2 · Verse 47".
    let verseRef: String

    @ObservedObject private var paywall = PaywallStore.shared
    @ObservedObject private var lang = LanguageManager.shared

    /// Pro: meanings start hidden so each word can be recalled first.
    @State private var studyMode = false
    /// Words the reader has revealed (or tapped) in study mode.
    /// Keyed by position, not by word: shlokas repeat words ("yuge yuge"),
    /// and two identical words must still reveal independently.
    @State private var revealed: Set<Int> = []
    /// The chunk the reader tapped, held in one line under the grid. Long
    /// phrases wrap over several lines in a chip, so this is where the whole
    /// gloss can be read at once. Free: it is part of basic word meanings.
    @State private var focused: Int?

    /// Chip widths scale with the reader's text size instead of staying fixed.
    @ScaledMetric(relativeTo: .caption) private var phraseWidth: CGFloat = 224
    @ScaledMetric(relativeTo: .caption) private var wordWidth: CGFloat = 168

    private var isHi: Bool { lang.current == .hindi }
    private var gloss: WordByWordVerse? { WordByWordStore.shared.verse(for: verseRef) }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header

            if let gloss {
                WrapLayout(spacing: 8, lineSpacing: 8) {
                    ForEach(Array(gloss.tokens.enumerated()), id: \.offset) { index, token in
                        chip(token, index: index)
                    }
                }
                focusLine
                footer
            } else {
                emptyState
            }
        }
        .onChange(of: verseRef) { _, _ in
            // A new verse starts a fresh pass; never carry a stale study state.
            studyMode = false
            revealed = []
            focused = nil
        }
    }

    // MARK: header

    private var header: some View {
        HStack(spacing: 6) {
            Text(isHi ? "शब्दार्थ" : "WORD BY WORD")
                .font(.system(size: 9.5, weight: .semibold))
                .tracking(1.6)
                .foregroundColor(.adaptiveGold)
            Spacer(minLength: 0)
            if paywall.isPro, gloss != nil {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        studyMode.toggle()
                        revealed = []
                    }
                    Haptics.tap()
                } label: {
                    Text(studyMode
                         ? (isHi ? "अर्थ दिखाएँ" : "Show meanings")
                         : (isHi ? "अभ्यास करें" : "Study mode"))
                        .font(.system(size: 10.5, weight: .semibold))
                        .foregroundColor(.adaptiveGold)
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: chips

    private func chip(_ token: WordByWordToken, index: Int) -> some View {
        let hidden = studyMode && !revealed.contains(index)
        return Button {
            if hidden {
                withAnimation(.easeOut(duration: 0.15)) { _ = revealed.insert(index) }
            } else {
                withAnimation(.easeOut(duration: 0.15)) {
                    focused = focused == index ? nil : index
                }
            }
            Haptics.tap()
        } label: {
            VStack(spacing: 2) {
                Text(token.word)
                    .font(.body)                                  // Dynamic Type
                    .foregroundColor(.adaptiveText)
                Text(token.iast)
                    .font(.caption2.weight(.medium))
                    .foregroundColor(.adaptiveGold.opacity(0.9))
                Text(hidden ? (isHi ? "याद करें" : "recall")
                            : token.meaning(in: lang.current))
                    .font(.caption)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.adaptiveSecondary)
                    .lineLimit(hidden ? 1 : 3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 9)
            .padding(.vertical, 6)
            .frame(maxWidth: token.isPhrase ? phraseWidth : wordWidth)
            .background(
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(Color.adaptiveGold.opacity(hidden ? 0.05 : 0.10))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .stroke(Color.adaptiveGold.opacity(hidden ? 0.18 : 0.26), lineWidth: 1)
            )
            .opacity(hidden ? 0.75 : 1)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(token.word), \(token.iast)")
        .accessibilityValue(hidden
                           ? (isHi ? "अर्थ छुपा है" : "meaning hidden")
                           : token.meaning(in: lang.current))
    }

    // MARK: focus line

    /// One readable line for the tapped chunk: the transliteration, the gloss
    /// in the reader's language, and whether it covers more than one word.
    @ViewBuilder
    private var focusLine: some View {
        if let focused, let gloss, gloss.tokens.indices.contains(focused) {
            let token = gloss.tokens[focused]
            VStack(alignment: .leading, spacing: 2) {
                Text(token.iast)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.adaptiveGold)
                Text(token.meaning(in: lang.current))
                    .font(.caption)
                    .foregroundColor(.adaptiveText)
                    .fixedSize(horizontal: false, vertical: true)
                if token.isPhrase {
                    Text(isHi ? "यह एक पद है, अलग शब्द नहीं"
                              : "printed as one chunk, not a single word")
                        .font(.caption2)
                        .foregroundColor(.adaptiveSecondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
        }
    }

    // MARK: footer

    @ViewBuilder
    private var footer: some View {
        if paywall.isPro {
            if studyMode {
                Text(isHi
                     ? "अर्थ छुपे हैं — हर शब्द याद करके टैप करें।"
                     : "Meanings hidden — recall each word, then tap to check.")
                    .font(.system(size: 10.5))
                    .foregroundColor(.adaptiveSecondary)
            }
        } else {
            Button {
                paywall.requestPaywall(reason: .wordByWordExpanded)
            } label: {
                HStack(spacing: 7) {
                    Image(systemName: "lock.fill").font(.system(size: 9, weight: .semibold))
                    Text(isHi ? "अभ्यास मोड · प्रो" : "Study mode · Pro")
                        .font(.system(size: 10.5, weight: .semibold))
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").font(.system(size: 9, weight: .semibold))
                }
                .foregroundColor(.adaptiveGold.opacity(0.9))
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(Color.adaptiveGold.opacity(0.08))
                )
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: empty state

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(isHi ? "इस श्लोक का शब्दार्थ अभी तैयार नहीं है।" : "Word by word isn't ready for this verse yet.")
                .font(.system(size: 12))
                .foregroundColor(.adaptiveText.opacity(0.9))
            Text(isHi
                 ? "हम हर शब्द का अर्थ अनुमान से नहीं लिखते — जो श्लोक तैयार हैं, वही यहाँ दिखते हैं।"
                 : "We don't guess meanings — only verses with a checked gloss appear here.")
                .font(.system(size: 10.5))
                .foregroundColor(.adaptiveSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Wrap layout
//
// Chips flow across lines and grow downward; the section sits inside cards that
// must never clip, so this measures its own height instead of assuming rows.

struct WrapLayout: Layout {
    var spacing: CGFloat = 8
    var lineSpacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var lineHeight: CGFloat = 0
        var widest: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > 0 && x + size.width > maxWidth {
                y += lineHeight + lineSpacing
                x = 0
                lineHeight = 0
            }
            x += size.width + spacing
            widest = max(widest, x - spacing)
            lineHeight = max(lineHeight, size.height)
        }
        return CGSize(width: min(widest, maxWidth), height: y + lineHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var lineHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > bounds.minX && x + size.width > bounds.maxX {
                y += lineHeight + lineSpacing
                x = bounds.minX
                lineHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            lineHeight = max(lineHeight, size.height)
        }
    }
}
