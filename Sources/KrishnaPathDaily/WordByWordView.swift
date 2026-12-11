import SwiftUI
import UIKit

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
//
// The presentation is split into pure value types (`WordByWordChipPresentation`,
// `WordByWordFocusPresentation`, `WordByWordStepper`, `WordByWordChipsLayout`,
// `WordByWordAccess`) so the tests can assert what the design claims — word
// versus phrase, both languages, what VoiceOver is told, when the layout
// degrades — without a snapshot runner.

struct WordByWordSection: View {
    /// The app's display reference, e.g. "Chapter 2 · Verse 47".
    let verseRef: String

    @ObservedObject private var paywall = PaywallStore.shared
    @ObservedObject private var lang = LanguageManager.shared

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// Pro: meanings start hidden so each word can be recalled first.
    @State private var studyMode = false
    /// Words the reader has revealed (or tapped) in study mode.
    /// Keyed by position, not by word: shlokas repeat words ("yuge yuge"),
    /// and two identical words must still reveal independently.
    @State private var revealed: Set<Int> = []
    /// The chunk the reader tapped, held in one line under the grid. Long
    /// phrases wrap over several lines in a chip, so this is where the whole
    /// gloss can be read at once, in both languages. Free: it is part of basic
    /// word meanings.
    @State private var focused: Int?

    /// Remembers the last chunk whose gloss was revealed, so a re-render never
    /// scrolls the page a second time for the same selection.
    @State private var revealDriver = GlossRevealDriver()

    /// Chip widths scale with the reader's text size instead of staying fixed.
    @ScaledMetric(relativeTo: .caption) private var phraseWidth: CGFloat = 224
    @ScaledMetric(relativeTo: .caption) private var wordWidth: CGFloat = 168

    private var isHi: Bool { lang.current == .hindi }
    private var gloss: WordByWordVerse? { WordByWordStore.shared.verse(for: verseRef) }
    private var layout: WordByWordChipsLayout {
        .forTextSize(isAccessibilitySize: dynamicTypeSize.isAccessibilitySize)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header

            if let gloss {
                chips(gloss)
                focusLine(gloss)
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
                .scaledFont(9.5, weight: .semibold)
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
                        .scaledFont(10.5, weight: .semibold)
                        .foregroundColor(.adaptiveGold)
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: chips

    /// Chips flow across lines at normal text sizes. At accessibility sizes the
    /// same chips are laid out one per line at full width: at 3x type a chunk
    /// needs the whole width to keep its Devanagari, IAST and meaning unclipped,
    /// and a reader at that size is scrolling anyway.
    @ViewBuilder
    private func chips(_ gloss: WordByWordVerse) -> some View {
        let presentations = gloss.tokens.enumerated().map { index, token in
            WordByWordChipPresentation(token: token, index: index,
                                       language: lang.current, isHidden: isHidden(index))
        }
        switch layout {
        case .wrap:
            WrapLayout(spacing: 8, lineSpacing: 8) {
                ForEach(presentations) { chip in
                    chipView(chip, fullWidth: false)
                }
            }
        case .singleColumn:
            VStack(spacing: 8) {
                ForEach(presentations) { chip in
                    chipView(chip, fullWidth: true)
                }
            }
        }
    }

    private func isHidden(_ index: Int) -> Bool {
        studyMode && !revealed.contains(index)
    }

    private func chipView(_ chip: WordByWordChipPresentation, fullWidth: Bool) -> some View {
        Button {
            if chip.isHidden {
                withAnimation(.easeOut(duration: 0.15)) { _ = revealed.insert(chip.index) }
            } else {
                withAnimation(.easeOut(duration: 0.15)) {
                    focused = focused == chip.index ? nil : chip.index
                }
            }
            Haptics.tap()
        } label: {
            VStack(alignment: fullWidth ? .leading : .center, spacing: 3) {
                // Devanagari is the thing being learned, so it gets the largest
                // type in the chip; the IAST supports it and the meaning stays
                // quiet until the chunk is read.
                Text(chip.word)
                    .font(.title3)                                // Dynamic Type
                    .foregroundColor(.adaptiveText)
                    .multilineTextAlignment(fullWidth ? .leading : .center)
                    .fixedSize(horizontal: false, vertical: true)
                Text(chip.iast)
                    .font(.caption.weight(.medium))
                    .foregroundColor(.adaptiveGold.opacity(0.9))
                    .multilineTextAlignment(fullWidth ? .leading : .center)
                    .fixedSize(horizontal: false, vertical: true)
                Text(chip.isHidden ? (isHi ? "याद करें" : "recall") : chip.meaning)
                    .font(.caption)
                    .lineSpacing(1)
                    .multilineTextAlignment(fullWidth ? .leading : .center)
                    .foregroundColor(.adaptiveSecondary)
                    .lineLimit(chip.isHidden ? 1 : nil)
                    .fixedSize(horizontal: false, vertical: true)
                // A phrase chunk wears a tag, so the difference between one word
                // and a chunk that covers several words is visible at a glance
                // and not left to a width the reader has to infer.
                if !chip.badge.isEmpty {
                    Text(chip.badge)
                        .font(.caption2.weight(.semibold))
                        .foregroundColor(.adaptiveGold)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 1)
                        .background(Capsule().fill(Color.adaptiveGold.opacity(0.14)))
                        // Announced through the chip's label, not as a stray word.
                        .accessibilityHidden(true)
                }
            }
            // The chip's own label is the accessibility label set below; the
            // three printed lines and the decorative tag are pixels, not
            // separate elements for VoiceOver to stop on.
            .accessibilityElement(children: .ignore)
            .padding(.horizontal, 9)
            .padding(.vertical, 6)
            .frame(maxWidth: fullWidth ? .infinity : (chip.isPhrase ? phraseWidth : wordWidth),
                   alignment: fullWidth ? .leading : .center)
            .background(
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(Color.adaptiveGold.opacity(chip.isHidden ? 0.05 : (chip.isPhrase ? 0.14 : 0.09)))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .stroke(Color.adaptiveGold.opacity(chip.isHidden ? 0.18 : (chip.isPhrase ? 0.55 : 0.24)),
                            lineWidth: chip.isPhrase && !chip.isHidden ? 1.5 : 1)
            )
            .opacity(chip.isHidden ? 0.75 : 1)
        }
        .buttonStyle(.plain)
        // No `.accessibilityElement(children:)` here: wrapping a Button in one
        // makes the tree hold the Button *and* a combined wrapper, so every chip
        // was announced twice. The label below replaces the button's own label
        // and keeps the decorative tag out of the tree.
        .accessibilityLabel(chip.accessibilityLabel)
        .accessibilityValue(chip.accessibilityValue)
        .accessibilityHint(chip.accessibilityHint)
        .accessibilityAddTraits(focused == chip.index ? AccessibilityTraits.isButton.union(.isSelected)
                                                      : AccessibilityTraits.isButton)
    }

    // MARK: focus line

    /// The tapped chunk in both languages at once, plus step controls for
    /// walking the verse chunk by chunk. All of it is basic learning and stays
    /// free; only study mode (recall) is Pro.
    @ViewBuilder
    private func focusLine(_ gloss: WordByWordVerse) -> some View {
        if let focus = WordByWordFocusPresentation(verse: gloss, index: focused, language: lang.current) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(focus.iast)
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.adaptiveGold)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 4)
                    Text(focus.counter)
                        .font(.caption2.monospacedDigit())
                        .foregroundColor(.adaptiveSecondary)
                        .accessibilityLabel(isHi
                                            ? "पद \(focus.index + 1), कुल \(focus.total)"
                                            : "chunk \(focus.index + 1) of \(focus.total)")
                }

                // The two glosses are what the tap asked for, so they are the
                // thing the scroll reveals — not the whole block, which can be
                // taller than the screen at the largest text sizes.
                VStack(alignment: .leading, spacing: 4) {
                    meaningRow(label: focus.englishLabel, text: focus.english, isHindi: false)
                    if focus.showsHindiRow, let hindi = focus.hindi {
                        meaningRow(label: focus.hindiLabel, text: hindi, isHindi: true)
                    }
                }
                .background(GlossReveal(token: focus.index, driver: revealDriver))

                if let note = focus.phraseNote {
                    Text(note)
                        .font(.caption2)
                        .foregroundColor(.adaptiveSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                stepperRow(focus.stepper)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .contain)
            .accessibilityLabel(isHi ? "चुना हुआ पद" : "selected chunk")
        }
    }

    /// One gloss in one language, tagged so the two can be compared without
    /// guessing which is which. An empty translation closes its row rather than
    /// printing a label with nothing after it.
    private func meaningRow(label: String, text: String, isHindi: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(label)
                .font(.caption2.weight(.semibold))
                .foregroundColor(.adaptiveGold.opacity(0.9))
                .frame(minWidth: isHindi ? 34 : 46, alignment: .leading)
            Text(text)
                .font(.caption)
                .foregroundColor(.adaptiveText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    private func stepperRow(_ stepper: WordByWordStepper) -> some View {
        HStack(spacing: 10) {
            Button {
                if let previous = stepper.previous {
                    withAnimation(.easeOut(duration: 0.12)) { focused = previous }
                    Haptics.tap()
                }
            } label: {
                HStack(spacing: 3) {
                    Image(systemName: "chevron.left").scaledFont(9, weight: .semibold)
                    Text(isHi ? "पिछला" : "Previous").scaledFont(10.5, weight: .semibold)
                }
                .foregroundColor(stepper.hasPrevious ? .adaptiveGold : .adaptiveSecondary.opacity(0.5))
            }
            .buttonStyle(.plain)
            .disabled(!stepper.hasPrevious)
            .accessibilityLabel(isHi ? "पिछला पद" : "previous chunk")

            Button {
                if let next = stepper.next {
                    withAnimation(.easeOut(duration: 0.12)) { focused = next }
                    Haptics.tap()
                }
            } label: {
                HStack(spacing: 3) {
                    Text(isHi ? "अगला" : "Next").scaledFont(10.5, weight: .semibold)
                    Image(systemName: "chevron.right").scaledFont(9, weight: .semibold)
                }
                .foregroundColor(stepper.hasNext ? .adaptiveGold : .adaptiveSecondary.opacity(0.5))
            }
            .buttonStyle(.plain)
            .disabled(!stepper.hasNext)
            .accessibilityLabel(isHi ? "अगला पद" : "next chunk")

            Spacer(minLength: 0)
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
                    .scaledFont(10.5)
                    .foregroundColor(.adaptiveSecondary)
            }
        } else {
            Button {
                paywall.requestPaywall(reason: .wordByWordExpanded)
            } label: {
                HStack(spacing: 7) {
                    Image(systemName: "lock.fill")
                        .scaledFont(9, weight: .semibold)
                        .accessibilityHidden(true)
                    Text(isHi ? "अभ्यास मोड · प्रो" : "Study mode · Pro")
                        .scaledFont(10.5, weight: .semibold)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .scaledFont(9, weight: .semibold)
                        .accessibilityHidden(true)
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
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text(isHi ? "इस श्लोक का शब्दार्थ अभी तैयार नहीं है।" : "Word by word isn't ready for this verse yet.")
                    .scaledFont(12)
                    .foregroundColor(.adaptiveText.opacity(0.9))
                Text(isHi
                     ? "हम हर शब्द का अर्थ अनुमान से नहीं लिखते — जो श्लोक तैयार हैं, वही यहाँ दिखते हैं।"
                     : "We don't guess meanings — only verses with a checked gloss appear here.")
                    .scaledFont(10.5)
                    .foregroundColor(.adaptiveSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // The verse itself has no gloss, but its words may still be glossed
            // elsewhere in the corpus. Those meanings are cited from where they
            // were checked; nothing is filled in here.
            if let sanskrit = shlokaSanskrit {
                SharedWordLookup(sanskrit: sanskrit)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// The shloka this section is describing, when the app can resolve it.
    private var shlokaSanskrit: String? {
        guard let parts = LemmaSurface.parse(ref: verseRef),
              let verse = GitaLibrary.verse(chapter: parts.chapter, verse: parts.verse) else { return nil }
        return verse.sanskrit
    }
}

// MARK: - Presentation models
//
// Pure values with no SwiftUI dependency beyond the language enum, so the tests
// can assert every claim the section makes about a chip, a gloss pair, the step
// controls, the layout fallback and the paywall boundary.

/// One chip: what it prints, how wide it may grow, and what VoiceOver announces.
struct WordByWordChipPresentation: Equatable, Identifiable {
    enum Kind: Equatable { case word, phrase }

    let index: Int
    let word: String
    let iast: String
    let kind: Kind
    /// How many words the printed chunk covers. 1 for a single word.
    let wordCount: Int
    /// The gloss in the reader's language.
    let meaning: String
    /// Study mode, not yet revealed.
    let isHidden: Bool
    let language: AppLanguage

    var id: Int { index }

    var isPhrase: Bool { kind == .phrase }

    /// The visible tag a phrase wears. Empty for a single word, so the two
    /// kinds are told apart by something printed, not only by chip width.
    var badge: String {
        guard isPhrase else { return "" }
        return language == .hindi ? "पद · \(wordCount) शब्द" : "phrase · \(wordCount) words"
    }

    var accessibilityLabel: String {
        guard isPhrase else { return "\(word), \(iast)" }
        return language == .hindi
            ? "\(word), \(iast), \(wordCount) शब्दों का पद"
            : "\(word), \(iast), a phrase of \(wordCount) words"
    }

    var accessibilityValue: String {
        guard isHidden else { return meaning }
        return language == .hindi ? "अर्थ छुपा है" : "meaning hidden"
    }

    var accessibilityHint: String {
        if isHidden {
            return language == .hindi ? "अर्थ देखने के लिए टैप करें" : "tap to reveal the meaning"
        }
        return language == .hindi ? "पूरा अर्थ नीचे पढ़ने के लिए टैप करें"
                                  : "tap to read the whole gloss below"
    }

    init(token: WordByWordToken, index: Int, language: AppLanguage, isHidden: Bool) {
        self.index = index
        word = token.word
        iast = token.iast
        kind = token.isPhrase ? .phrase : .word
        wordCount = max(1, token.iast.split(separator: " ").count)
        meaning = token.meaning(in: language)
        self.isHidden = isHidden
        self.language = language
    }
}

/// The tapped chunk: both languages side by side so they can be compared, and
/// the step controls for walking the rest of the verse. `hindi` is nil when the
/// dataset has no Hindi gloss, so the row closes instead of printing empty.
struct WordByWordFocusPresentation: Equatable {
    let index: Int
    let total: Int
    let iast: String
    let english: String
    let hindi: String?
    let isPhrase: Bool
    let language: AppLanguage

    var showsHindiRow: Bool { hindi != nil }

    var counter: String { "\(index + 1) / \(total)" }

    var englishLabel: String { language == .hindi ? "अंग्रेज़ी" : "English" }
    var hindiLabel: String { language == .hindi ? "हिन्दी" : "Hindi" }

    var phraseNote: String? {
        guard isPhrase else { return nil }
        return language == .hindi ? "यह एक पद है, अलग शब्द नहीं"
                                  : "printed as one chunk, not a single word"
    }

    var stepper: WordByWordStepper {
        WordByWordStepper(total: total, current: index)
    }

    init?(verse: WordByWordVerse, index: Int?, language: AppLanguage) {
        guard let index, verse.tokens.indices.contains(index) else { return nil }
        let token = verse.tokens[index]
        self.index = index
        total = verse.tokens.count
        iast = token.iast
        english = token.meaning
        hindi = (token.hindi?.isEmpty == false) ? token.hindi : nil
        isPhrase = token.isPhrase
        self.language = language
    }
}

/// Moving through a verse's chunks without hunting for the next chip. The
/// controls stop at the ends rather than wrapping, so the reader always knows
/// where they are.
struct WordByWordStepper: Equatable {
    let total: Int
    let current: Int?

    var hasNext: Bool {
        guard total > 0 else { return false }
        return (current ?? -1) + 1 < total
    }

    var hasPrevious: Bool { (current ?? 0) > 0 }

    var next: Int? { hasNext ? (current ?? -1) + 1 : nil }

    var previous: Int? { hasPrevious ? (current ?? 0) - 1 : nil }

    var counter: String { "\(min((current ?? -1) + 1, total)) / \(total)" }
}

/// The last chunk whose gloss was scrolled into view. Held in the section's
/// state so SwiftUI rebuilding the block does not re-scroll for the same chunk.
@MainActor
final class GlossRevealDriver {
    var lastToken: Int?
}

/// Brings the selected chunk's gloss into view.
///
/// Four screens host this section, each with its own `ScrollView`, so rather than
/// teach all four about scrolling, the block asks its enclosing scroll view to
/// reveal it — the scroll a reader would otherwise have to make by hand after
/// tapping a chunk near the bottom of the grid. The block's own frame is the
/// anchor, so what is revealed is exactly the English and Hindi rows.
private struct GlossReveal: UIViewRepresentable {
    /// Identifies the current selection.
    let token: Int
    let driver: GlossRevealDriver

    func makeUIView(context: Context) -> RevealView { RevealView() }

    func updateUIView(_ view: RevealView, context: Context) {
        view.reveal(token: token, driver: driver)
    }

    final class RevealView: UIView {
        /// The chunk still waiting to be revealed, if any.
        private var pending: Int?
        private var attempts = 0

        func reveal(token: Int, driver: GlossRevealDriver) {
            guard driver.lastToken != token else { return }
            driver.lastToken = token
            pending = token
            attempts = 0
            // Let the new block be laid out before asking for its frame.
            DispatchQueue.main.async { [weak self] in self?.scrollIfNeeded() }
        }

        /// Layout is the signal that a frame exists at all — at the largest text
        /// sizes the block takes longer to settle than one run loop.
        override func layoutSubviews() {
            super.layoutSubviews()
            if pending != nil { scrollIfNeeded() }
        }

        private func scrollIfNeeded() {
            guard pending != nil, let scroll = enclosingScrollView() else { return }
            guard bounds.height > 0, scroll.bounds.height > 0 else {
                attempts += 1
                if attempts < 30 {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
                        self?.scrollIfNeeded()
                    }
                }
                return
            }

            // The floating tab bar sits over the bottom of the scroll view. Keep
            // the block clear of it, so the Hindi row is not the row that hides.
            let clearance: CGFloat = 96
            let visible = scroll.bounds
            let block = convert(bounds, to: scroll)
            if block.minY >= visible.minY, block.maxY <= visible.maxY - clearance {
                pending = nil
                attempts = 0
                return
            }

            var target = block.insetBy(dx: -12, dy: -12)
            if block.height + clearance < visible.height {
                target.size.height += clearance
            } else {
                // Taller than the screen (largest text sizes): show its top.
                target.origin.y = block.minY - 12
            }
            // First pass animates; the retries are silent corrections for a
            // content size that is still growing as the new block settles.
            scroll.scrollRectToVisible(target, animated: attempts == 0)
            attempts += 1
            guard attempts < 8 else { pending = nil; attempts = 0; return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) { [weak self] in
                self?.scrollIfNeeded()
            }
        }

        private func enclosingScrollView() -> UIScrollView? {
            var view: UIView? = superview
            while let candidate = view {
                if let scroll = candidate as? UIScrollView { return scroll }
                view = candidate.superview
            }
            return nil
        }
    }
}

/// Which layout the chips use. At accessibility text sizes the two-column wrap
/// becomes one full-width column: at 3x type a chunk needs the whole width to
/// keep its Devanagari, IAST and both meanings unclipped. That degradation is a
/// decision, so it is named and tested rather than left to the layout engine.
enum WordByWordChipsLayout: Equatable {
    case wrap
    case singleColumn

    static func forTextSize(isAccessibilitySize: Bool) -> WordByWordChipsLayout {
        isAccessibilitySize ? .singleColumn : .wrap
    }
}

/// What the paywall may and may not touch. Reading a verse word by word, seeing
/// a chunk's gloss in either language and stepping through the chunks are basic
/// learning and stay free; study mode only adds recall practice over the same
/// checked data.
enum WordByWordAccess {
    static func canReadGloss(isPro: Bool) -> Bool { true }
    static func canFocusChunk(isPro: Bool) -> Bool { true }
    static func canStepChunks(isPro: Bool) -> Bool { true }
    static func canStudy(isPro: Bool) -> Bool { isPro }
}

// MARK: - Wrap layout
//
// Chips flow across lines and grow downward; the section sits inside cards that
// must never clip, so this measures its own height instead of assuming rows.

struct WrapLayout: Layout {
    var spacing: CGFloat = 8
    var lineSpacing: CGFloat = 8

    /// A chip is measured inside the width it is given. At the largest text
    /// sizes a scaled phrase chip is wider than the phone; without this it
    /// would be drawn past the edge and the end of the chunk would be lost.
    private func fitted(_ subview: Subviews.Element, width: CGFloat) -> CGSize {
        let natural = subview.sizeThatFits(.unspecified)
        guard width.isFinite, natural.width > width else { return natural }
        return subview.sizeThatFits(ProposedViewSize(width: width, height: nil))
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var lineHeight: CGFloat = 0
        var widest: CGFloat = 0

        for subview in subviews {
            let size = fitted(subview, width: maxWidth)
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
            let size = fitted(subview, width: bounds.width)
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

// MARK: - Shared words on an unglossed verse
//
// An unglossed shloka still contains words the corpus has already translated —
// `कर्म`, `ज्ञान`, `श्रद्धा` recur for hundreds of verses. This block lets a
// reader tap one and read the meaning it already has, quoted with the verse it
// was checked in (`LemmaGlossIndex`). It is not this verse's gloss: every word
// shown is a word the corpus printed and glossed somewhere else, and the
// citation says where. A word with no citation is not shown at all.
struct SharedWordLookup: View {
    let sanskrit: String

    @ObservedObject private var lang = LanguageManager.shared
    @State private var selected: LemmaGlossEntry?

    private var isHi: Bool { lang.current == .hindi }

    private var known: [KnownShlokaWord] {
        LemmaGlossIndex.shared.knownWords(inSanskrit: sanskrit)
    }

    private var presentation: SharedWordsPresentation {
        SharedWordsPresentation(words: known.map(\.word), language: lang.current)
    }

    var body: some View {
        if !presentation.isEmpty {
            content
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text(presentation.title)
                .scaledFont(9.5, weight: .semibold)
                .tracking(1.6)
                .foregroundColor(.adaptiveGold)

            Text(presentation.explanation)
                .scaledFont(10.5)
                .foregroundColor(.adaptiveSecondary)
                .fixedSize(horizontal: false, vertical: true)

            WrapLayout(spacing: 6, lineSpacing: 6) {
                ForEach(known) { item in
                    wordButton(item.word, entries: item.entries)
                }
            }

            if let selected { lookupCard(selected) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.adaptiveGold.opacity(0.06))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.adaptiveGold.opacity(0.18), lineWidth: 1)
        )
    }

    private func wordButton(_ word: String, entries: [LemmaGlossEntry]) -> some View {
        let isOn = selected?.word == word
        let meaning = entries.first?.meaning(in: lang.current) ?? ""
        let citation = LemmaCitation(refs: entries.map(\.ref), language: lang.current)
        return Button {
            withAnimation(.easeOut(duration: 0.15)) {
                selected = isOn ? nil : entries.first
            }
            Haptics.tap()
        } label: {
            Text(word)
                .scaledFont(13, weight: .medium)
                .foregroundColor(isOn ? .adaptiveGold : .adaptiveText)
                .padding(.horizontal, 9)
                .padding(.vertical, 6)
                .background(
                    Capsule().fill(Color.adaptiveGold.opacity(isOn ? 0.18 : 0.08))
                )
                .overlay(
                    Capsule().stroke(Color.adaptiveGold.opacity(isOn ? 0.45 : 0.2), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        // The lookup is a meaning, so VoiceOver gets the meaning — not just the
        // Devanagari, which a sighted reader would tap to find out.
        .accessibilityLabel("\(word), \(meaning)")
        .accessibilityHint(citation.text)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : [.isButton])
    }

    private func lookupCard(_ entry: LemmaGlossEntry) -> some View {
        let refs = known.first { $0.word == entry.word }?.entries.map(\.ref) ?? [entry.ref]
        let citation = LemmaCitation(refs: refs, language: lang.current)
        return VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(entry.word)
                    .scaledFont(19, weight: .regular)
                    .foregroundColor(.adaptiveText)
                if entry.isPhrase {
                    Text(isHi ? "पद" : "phrase")
                        .scaledFont(8.5, weight: .semibold)
                        .foregroundColor(.adaptiveGold)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(Color.adaptiveGold.opacity(0.12)))
                }
                Spacer(minLength: 0)
            }
            Text(entry.iast)
                .scaledFont(11.5, weight: .medium)
                .foregroundColor(.adaptiveGold)
            Text(entry.meaning(in: lang.current))
                .scaledFont(13)
                .foregroundColor(.adaptiveText.opacity(0.92))
                .fixedSize(horizontal: false, vertical: true)
            Text(citation.text)
                .scaledFont(10.5)
                .foregroundColor(.adaptiveSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.adaptiveCard)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(Color.adaptiveGold.opacity(0.25), lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
    }
}
